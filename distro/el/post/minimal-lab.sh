#!/bin/bash
set -euo pipefail

authselect_profile=927_stig
authselect_profile_name='927 Stig authentication profile'

# Enable first-boot provisioning and Proxmox guest reporting in every clone.
systemctl enable cloud-init-local.service cloud-init.service cloud-config.service cloud-final.service qemu-guest-agent.service

# Keep cloned systems synchronized with publicly available NTP servers.
cat <<'EOF.chrony' > /etc/chrony.conf
pool 2.pool.ntp.org iburst
sourcedir /run/chrony-dhcp
driftfile /var/lib/chrony/drift
makestep 1.0 3
rtcsync
keyfile /etc/chrony.keys
ntsdumpdir /var/lib/chrony
leapsectz right/UTC
logdir /var/log/chrony
EOF.chrony

# Reset cloud-init state and machine identity without starting another boot.
cloud-init clean --logs --machine-id --seed

# Each clone must generate its own SSH host keys on first boot.
rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub

# Audit rules are installed into the image; auditd loads them on first boot.
install -m 0600 /usr/share/audit/sample-rules/10-base-config.rules /etc/audit/rules.d/10-927-base.rules
install -m 0600 /usr/share/audit/sample-rules/30-stig.rules /etc/audit/rules.d/30-927-stig.rules

cat <<'EOF.auditd' > /etc/audit/rules.d/90-927-stig.rules
# Audit privileged actions, kernel modules, file deletion and mount changes.
-a always,exit -F arch=b64 -S init_module,finit_module,delete_module -F key=modules
-a always,exit -F arch=b32 -S init_module,finit_module,delete_module -F key=modules
-a always,exit -F arch=b64 -S unlink,unlinkat,rename,renameat,rmdir -F auid>=1000 -F auid!=unset -F key=delete
-a always,exit -F arch=b32 -S unlink,unlinkat,rename,renameat,rmdir -F auid>=1000 -F auid!=unset -F key=delete
-a always,exit -F arch=b64 -S mount,umount,umount2 -F auid>=1000 -F auid!=unset -F key=mounts
-a always,exit -F arch=b32 -S mount,umount,umount2 -F auid>=1000 -F auid!=unset -F key=mounts
-w /etc/sudoers -p wa -k scope
-w /etc/sudoers.d -p wa -k scope
-w /etc/cron.d -p wa -k cron
-w /var/spool/cron -p wa -k cron
-w /etc/audit -p wa -k audit_config
--loginuid-immutable
EOF.auditd
chmod 0600 /etc/audit/rules.d/90-927-stig.rules

# Watch installed privileged programs used for account and system administration.
for audit_command in /usr/bin/sudo /usr/bin/sudoedit /usr/bin/su /usr/bin/passwd \
  /usr/bin/chage /usr/bin/chsh /usr/bin/crontab /usr/bin/gpasswd \
  /usr/bin/newgrp /usr/bin/mount /usr/bin/umount /usr/sbin/useradd \
  /usr/sbin/usermod /usr/sbin/init /usr/sbin/reboot /usr/sbin/poweroff \
  /usr/sbin/shutdown /usr/sbin/insmod /usr/sbin/rmmod /usr/sbin/modprobe; do
  if [[ -f "${audit_command}" ]]; then
    printf '%s\n' "-a always,exit -F path=${audit_command} -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged" >> /etc/audit/rules.d/90-927-stig.rules
  fi
done

# Prevent changes to the loaded audit rules until the next reboot.
printf '%s\n' '-e 2' > /etc/audit/rules.d/99-927-finalize.rules
chmod 0600 /etc/audit/rules.d/99-927-finalize.rules

# AIDE monitors the audit utilities and creates a fresh baseline for each clone.
install -d -m 0750 /etc/aide.d
cat <<'EOF.aide-policy' > /etc/aide.d/927-audit.conf
/usr/sbin/(auditctl|auditd|ausearch|aureport|autrace|augenrules)$ p+i+n+u+g+s+b+acl+xattrs+sha512
EOF.aide-policy
chmod 0600 /etc/aide.d/927-audit.conf

install -d -m 0700 /var/lib/aide /var/log/aide
cat <<'EOF.aide-init' > /usr/local/sbin/927-aide-init
#!/bin/bash
set -euo pipefail
umask 077

# Do not bless an incomplete or failed cloud-init deployment as a baseline.
if ! /usr/bin/cloud-init status --wait; then
  /usr/bin/logger -p authpriv.err -t 927-aide 'Baseline not created: cloud-init did not complete successfully.'
  exit 1
fi
if [[ -e /var/lib/aide/aide.db.gz ]]; then
  exit 0
fi
if ! /usr/sbin/aide --init; then
  /usr/bin/logger -p authpriv.err -t 927-aide 'AIDE baseline initialization failed.'
  exit 1
fi
if [[ ! -s /var/lib/aide/aide.db.new.gz ]]; then
  /usr/bin/logger -p authpriv.err -t 927-aide 'AIDE produced no baseline database.'
  exit 1
fi
mv /var/lib/aide/aide.db.new.gz /var/lib/aide/aide.db.gz
/usr/bin/logger -p authpriv.notice -t 927-aide 'AIDE baseline initialized after cloud-init.'
EOF.aide-init
chmod 0700 /usr/local/sbin/927-aide-init

cat <<'EOF.aide-check' > /usr/local/sbin/927-aide-check
#!/bin/bash
set -uo pipefail
umask 077
if [[ ! -s /var/lib/aide/aide.db.gz ]]; then
  /usr/bin/logger -p authpriv.err -t 927-aide 'AIDE check failed: baseline database is missing.'
  exit 1
fi
/usr/sbin/aide --check
result=$?
if [[ ${result} -eq 0 ]]; then
  /usr/bin/logger -p authpriv.notice -t 927-aide 'AIDE check completed without detected changes.'
else
  /usr/bin/logger -p authpriv.warning -t 927-aide "AIDE check reported changes or an error (exit ${result}); inspect the service journal and /var/log/aide/aide.log."
fi
exit "${result}"
EOF.aide-check
chmod 0700 /usr/local/sbin/927-aide-check

cat <<'EOF.aide-init-service' > /etc/systemd/system/927-aide-init.service
[Unit]
Description=Initialize the AIDE baseline after cloud-init
After=cloud-final.service
ConditionPathExists=!/var/lib/aide/aide.db.gz

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/927-aide-init
TimeoutStartSec=infinity

[Install]
WantedBy=cloud-final.service
EOF.aide-init-service

cat <<'EOF.aide-check-service' > /etc/systemd/system/927-aide-check.service
[Unit]
Description=Check file integrity with AIDE
Requires=927-aide-init.service
After=927-aide-init.service

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/927-aide-check
TimeoutStartSec=infinity
EOF.aide-check-service

cat <<'EOF.aide-timer' > /etc/systemd/system/927-aide-check.timer
[Unit]
Description=Run the daily AIDE integrity check

[Timer]
OnCalendar=*-*-* 03:15:00
Persistent=true

[Install]
WantedBy=timers.target
EOF.aide-timer
systemctl enable 927-aide-init.service 927-aide-check.timer

# authselect
authselect create-profile ${authselect_profile} -b sssd
printf '%s\n' "${authselect_profile_name}" > /etc/authselect/custom/${authselect_profile}/README

cat << EOF.authselect.password-auth > /etc/authselect/custom/${authselect_profile}/password-auth
auth        required                                     pam_deny.so # Smartcard authentication is required     {include if "with-smartcard-required"}
auth        required                                     pam_faillock.so preauth silent                         {include if "with-faillock"}
auth        sufficient                                   pam_u2f.so cue                                         {include if "with-pam-u2f"}
auth        required                                     pam_u2f.so cue {if not "without-pam-u2f-nouserok":nouserok} {include if "with-pam-u2f-2fa"}
auth        [default=1 ignore=ignore success=ok]         pam_usertype.so isregular
auth        [default=1 ignore=ignore success=ok]         pam_localuser.so
auth        sufficient                                   pam_unix.so
auth        [default=1 ignore=ignore success=ok]         pam_usertype.so isregular
auth        sufficient                                   pam_sss.so forward_pass
auth        required                                     pam_faillock.so authfail                               {include if "with-faillock"}
auth        optional                                     pam_gnome_keyring.so auto_start                        {include if "with-pam-gnome-keyring"}
auth        required                                     pam_deny.so

account     required                                     pam_access.so                                          {include if "with-pamaccess"}
account     required                                     pam_faillock.so                                        {include if "with-faillock"}
account     required                                     pam_unix.so
account     sufficient                                   pam_localuser.so                                       {exclude if "with-files-access-provider"}
account     sufficient                                   pam_usertype.so issystem
account     [default=bad success=ok user_unknown=ignore] pam_sss.so
account     required                                     pam_permit.so

password    requisite                                    pam_pwquality.so local_users_only
password    [default=1 ignore=ignore success=ok]         pam_localuser.so                                       {include if "with-pwhistory"}
password    requisite                                    pam_pwhistory.so use_authtok                           {include if "with-pwhistory"}
password    sufficient                                   pam_unix.so sha512 shadow use_authtok rounds=100000
password    [success=1 default=ignore]                   pam_localuser.so
password    sufficient                                   pam_sss.so use_authtok
password    required                                     pam_deny.so

session     optional                                     pam_keyinit.so revoke
session     required                                     pam_limits.so
-session    optional                                     pam_systemd.so
session     optional                                     pam_oddjob_mkhomedir.so                               {include if "with-mkhomedir"}
session     [success=1 default=ignore]                   pam_succeed_if.so service in crond quiet use_uid
session     required                                     pam_unix.so
session     optional                                     pam_sss.so
session     optional                                     pam_gnome_keyring.so auto_start                        {include if "with-pam-gnome-keyring"}
EOF.authselect.password-auth

cat << EOF.authselect.system-auth > /etc/authselect/custom/${authselect_profile}/system-auth
auth        required                                     pam_env.so
auth        required                                     pam_faildelay.so delay=2000000
auth        required                                     pam_faillock.so preauth silent                         {include if "with-faillock"}
auth        [success=1 default=ignore]                   pam_succeed_if.so service notin login:gdm:xdm:kdm:kde:xscreensaver:gnome-screensaver:kscreensaver quiet use_uid {include if "with-smartcard-required"}
auth        [success=done ignore=ignore default=die]     pam_sss.so require_cert_auth ignore_authinfo_unavail   {include if "with-smartcard-required"}
auth        sufficient                                   pam_fprintd.so                                         {include if "with-fingerprint"}
auth        sufficient                                   pam_u2f.so cue                                         {include if "with-pam-u2f"}
auth        required                                     pam_u2f.so cue {if not "without-pam-u2f-nouserok":nouserok} {include if "with-pam-u2f-2fa"}
auth        [default=1 ignore=ignore success=ok]         pam_usertype.so isregular
auth        [default=1 ignore=ignore success=ok]         pam_localuser.so                                       {exclude if "with-smartcard"}
auth        [default=2 ignore=ignore success=ok]         pam_localuser.so                                       {include if "with-smartcard"}
auth        [success=done authinfo_unavail=ignore user_unknown=ignore ignore=ignore default=die] pam_sss.so try_cert_auth {include if "with-smartcard"}
auth        sufficient                                   pam_unix.so {if not "without-nullok":nullok}
auth        [default=1 ignore=ignore success=ok]         pam_usertype.so isregular                              {include if "with-gssapi"}
auth        sufficient                                   pam_sss_gss.so                                         {include if "with-gssapi"}
auth        [default=1 ignore=ignore success=ok]         pam_usertype.so isregular
auth        sufficient                                   pam_sss.so forward_pass
auth        required                                     pam_faillock.so authfail                               {include if "with-faillock"}
auth        optional                                     pam_gnome_keyring.so only_if=login auto_start          {include if "with-pam-gnome-keyring"}
auth        required                                     pam_deny.so

account     required                                     pam_access.so                                          {include if "with-pamaccess"}
account     required                                     pam_faillock.so                                        {include if "with-faillock"}
account     required                                     pam_unix.so
account     sufficient                                   pam_localuser.so                                       {exclude if "with-files-access-provider"}
account     sufficient                                   pam_usertype.so issystem
account     [default=bad success=ok user_unknown=ignore] pam_sss.so
account     required                                     pam_permit.so

password    requisite                                    pam_pwquality.so local_users_only
password    [default=1 ignore=ignore success=ok]         pam_localuser.so                                       {include if "with-pwhistory"}
password    requisite                                    pam_pwhistory.so use_authtok                           {include if "with-pwhistory"}
password    sufficient                                   pam_unix.so sha512 shadow rounds=100000 {if not "without-nullok":nullok} use_authtok
password    [success=1 default=ignore]                   pam_localuser.so
password    sufficient                                   pam_sss.so use_authtok
password    required                                     pam_deny.so

session     optional                                     pam_keyinit.so revoke
session     required                                     pam_limits.so
-session    optional                                     pam_systemd.so
session     optional                                     pam_oddjob_mkhomedir.so                               {include if "with-mkhomedir"}
session     [success=1 default=ignore]                   pam_succeed_if.so service in crond quiet use_uid
session     required                                     pam_unix.so
session     optional                                     pam_sss.so
session     optional                                     pam_gnome_keyring.so only_if=login auto_start          {include if "with-pam-gnome-keyring"}
EOF.authselect.system-auth

# select authselect profile
authselect select custom/927_stig with-faillock without-nullok with-pwhistory --force

# cron
chmod 700 /etc/cron.d
chmod 700 /etc/cron.daily
chmod 700 /etc/cron.hourly
chmod 700 /etc/cron.monthly
chmod 700 /etc/cron.weekly
chmod 600 /etc/crontab

# logindefs
cat << EOF.logindefs > /etc/login.defs
MAIL_DIR                                /var/spool/mail
UMASK                                   022
HOME_MODE                               0700
PASS_MAX_DAYS                           60
PASS_MIN_DAYS                           1
PASS_WARN_AGE                           7
UID_MIN                                 1000
UID_MAX                                 60000
SYS_UID_MIN                             201
SYS_UID_MAX                             999
SUB_UID_MIN                             100000
SUB_UID_MAX                             600100000
SUB_UID_COUNT                           65536
GID_MIN                                 1000
GID_MAX                                 60000
SYS_GID_MIN                             201
SYS_GID_MAX                             999
SUB_GID_MIN                             100000
SUB_GID_MAX                             300100000
SUB_GID_COUNT                           65536

ENCRYPT_METHOD                          SHA512
SHA_CRYPT_MAX_ROUNDS                    100000
SHA_CRYPT_MIN_ROUNDS                    100000
USERGROUPS_ENAB                         yes
CREATE_HOME                             yes
HMAC_CRYPTO_ALGO                        SHA512

FAIL_DELAY                              4
EOF.logindefs

# faillock
cat << EOF.faillock > /etc/security/faillock.conf
audit
even_deny_root

dir = /var/log/faillock
deny = 3
fail_interval = 900
unlock_time = 0
EOF.faillock

if [[ ! -d /var/log/faillock ]]; then
  mkdir -p /var/log/faillock
  chmod 0755 /var/log/faillock
  semanage fcontext -a -t faillog_t '/var/log/faillock(/.*)?'
  restorecon -R -v /var/log/faillock

fi

# kdump
systemctl mask --now kdump.service

# pam - su
cat << EOF.pam-su > /etc/pam.d.su
#%PAM-1.0
auth		  required	  pam_env.so
auth		  sufficient	pam_rootok.so

# Uncomment the following line to implicitly trust users in the "wheel" group.
#auth		  sufficient	pam_wheel.so trust use_uid

# Uncomment the following line to require a user to be in the "wheel" group.
auth		  required	  pam_wheel.so use_uid
auth		  substack	  system-auth
auth		  include		  postlogin

account		sufficient	pam_succeed_if.so uid = 0 use_uid quiet
account		include		  system-auth

password	include		  system-auth

session		include		  system-auth
session		include		  postlogin
session		optional	  pam_xauth.so
EOF.pam-su

# pwage
for user in $( cat /etc/passwd | grep /bin/bash$ | awk -F":" '{print $1}' ); do
  chage -M 60 ${user}
  chage -m 1 ${user}
done

# pwhistory
cat << EOF.pwhistory > /etc/security/pwhistory.conf
enforce_for_root

remember = 5
EOF.pwhistory

# pwquality
cat << EOF.pwquality > /etc/security/pwquality.conf.d/927.conf
enforce_for_root

dcredit = -1
dictcheck = 1
difok = 8
lcredit = -1
maxclassrepeat = 4
maxrepeat = 3
minclass = 4
minlen = 15
ocredit = -1
retry = 3
ucredit = -1
EOF.pwquality

# systemd
cat << EOF.systemd-system > /etc/systemd/system.conf
CtrlAltDelBurstAction=none
EOF.systemd-system

# systemctl mask ctrl-alt-del.target

# write luks password to file
# this will be replaced later with a secret service lookup
grep -E "^tmpfs[[:space:]]+/dev/shm" /etc/fstab || echo 'tmpfs  /dev/shm  tmpfs  defaults,nodev,nosuid,noexec,mode=1777  0  0' >> /etc/fstab

mkdir -p /usr/local/etc/927/luks
printf '%s' '1qaz2wsx!QAZ@WSX' > /usr/local/etc/927/luks/dev_sda2

luks_device=/dev/sda2
passphrase_file=/usr/local/etc/927/luks/dev_sda2

clevis luks bind -y -k "${passphrase_file}" \
  -d "${luks_device}" tpm2 '{}'

dracut -fv --regenerate-all
clevis luks list -d "${luks_device}"