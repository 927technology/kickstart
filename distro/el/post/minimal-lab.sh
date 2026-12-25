#!/bin/bash
set -euo pipefail

# Enable first-boot provisioning and Proxmox guest reporting in every clone.
systemctl enable cloud-init-local.service cloud-init.service cloud-config.service cloud-final.service qemu-guest-agent.service

# Reset cloud-init state and machine identity without starting another boot.
cloud-init clean --logs --machine-id --seed

# Each clone must generate its own SSH host keys on first boot.
rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub

# authselect
authselect create-profile 927_stig
cat << EOF.authselect.password-auth > /etc/authselect/custom/927_stig/password-auth
auth        required                    pam_env.so
auth        sufficient                  pam_unix.so try_first_pass
auth        required                    pam_deny.so

account     required                    pam_unix.so

password    requisite                   pam_pwquality.so try_first_pass local_users_only retry=3 authok_type=
password    suffiient                   pam_pwquality.so try_first_pass use_authok sha512 shadow rounds=100000
password    required                    pam_deny.so

session     optional                    pam_keyinit.so revoke
session     required                    pam_limits.so
-session    optional                    pam_systemd.so
session     [success=1 default=ignore]  pam_succeed_if.so service in crond quiet use_uid
session     required                    pam_unix.so
EOF.authselect.password-auth

cat << EOF.authselect.system-auth > /etc/authselect/custom/927_stig/system-auth
auth        required                    pam_env.so
auth        sufficient                  pam_unix.so try_first_pass
auth        required                    pam_deny.so

account     required                    pam_unix.so

password    required                    pam_unix.so
password    suffiient                   pam_pwquality.so try_first_pass local_users_only retry=3 authok_type= rounds=100000
password    required                    pam_deny.so

session     optionsl                    pam_keyinit.so revoke
session     required                    pam_deny.so
-session    optional                    pam_systemd.so
session     [success=1 default=ignore]  pam_succeed_if.so service in crond quiet use_uid
session     required                    pam_unix.so
EOF.authselect.system-auth

# select authselect profile
# authselect select custom/927_stig

# logindefs
cat << EOF.logindefs > /etc/login.defs
MAIL_DIR                                /var/spool/mail
UMASK                                   022
HOME_MODE                               0700
PASS_MAX_DAYS                           99999
PAS_MIN_DAYS                            0
PASS_WARN_AGE                           7
UID_MIN                                 1000
UID_MAX                                 60000
SYS_UID_MIN                             201
SYS_UID_MAX                             999
SUB_UID_MIN                             100000
SUB_UID_MAX                             600100000
SUB_ID_COUNT                            65536
GID_MIN                                 1000
GID_MAX                                 60000
SYS_GID_MIN                             201
SYS_GID_MAX                             999
SUB_GID_MIN                             100000
SUB_GID_MAX                             300100000
SUB_GID_COUNT                           65536

ENCRYPT_METHOD                          SHA512
SHA_CRYPT_MAX_ROUNDS                    100000
USERGROUPS_ENAB                         yes
CREATE_HOME                             yes
HMAC_CRYPTO_ALGO                        SHA512
# PASS_MAX_DAYS                           180
# PASS_MIN_DAYS                           1
EOF.logindefs

# password
cat << EOF.password > /etc/pam.d/password-auth
auth        required                    pam_env.so
auth        required                    pam_faillock.so preauth
auth        required                    pam_faillock.so authfail
auth        sufficient                  pam_unix.so try_first_pass nullok
auth        required                    pam_deny.so

account     required                    pam_unix.so
account     required                    pam_faillock.so

password    requisite                   pam_pwquality.so try_first_pass local_users_only retry=3 authok_type=
password    sufficient                  pam_unix.so try_first_pass use_authok nullok sha512 shadow
password    required                    pam_deny.so

session     optional                    pam_keyinit.so revoke
session     required                    pam_limits.so
-session    optional                    pam_systemd.so
session     [success=1 default=ignore]  pam_succeed_if.so service in crond quiet use_uid
session     required                    pam_unix.so
EOF.password

# pwquality
cat << EOF.pwquality > /etc/security/pwquality.conf.d/927.conf
crypt_style = sha512
dcredit = -1
dictcheck=1
difok = 8
enforce_for_root
lcredit = -1
maxclassrepeat = 4
maxrepeat = 3
minclass = 4
minlen = 15
ocredit = -1
ucredit = -1
EOF.pwquality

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