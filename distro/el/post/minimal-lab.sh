#!/bin/bash
set -euo pipefail

# Vulnerability references identify related controls, not verified compliance.


# AIDE
# Vulnerability IDs: V-271496 (open), V-271497 (deferred), V-271498, V-271499, V-271500, V-271569

# aide
cat << 'EOF.aide' > /etc/aide.conf
@@define DBDIR /var/lib/aide
@@define LOGDIR /var/log/aide

database_in=file:@@{DBDIR}/aide.db.gz

database_out=file:@@{DBDIR}/aide.db.new.gz

gzip_dbout=yes

database_attrs=H
database_add_metadata=yes

config_check_warn_unrestricted_rules=false

num_workers=4

log_level=warning

report_level=changed_attributes
report_format=plain
report_grouped=yes
report_summarize_changes=yes
report_quiet=no
report_base16=no
report_url=file:@@{LOGDIR}/aide.log
report_url=stdout

ALLXTRAHASHES = sha512
EVERYTHING = R+sha512+acl+xattrs
NORMAL = R+sha512+acl+xattrs-m-c
CONTENT = ftype+sha512+acl+xattrs
DIR = ftype+p+i+l+n+u+g+acl+selinux+xattrs+sha512
PERMS = ftype+p+u+g+sha512+acl+selinux+xattrs
LOG = p+ftype+u+g+n+ANF+ARF+selinux+xattrs+sha512+acl
DATAONLY = ftype+p+l+n+u+g+s+acl+selinux+xattrs+sha512

@@include /etc/aide.d ^[a-zA-Z0-9_-]+\.conf$

/boot   NORMAL
/bin    NORMAL
/sbin   NORMAL
/lib    NORMAL
/lib64  NORMAL
/opt    CONTENT
/usr    NORMAL
!/usr/src
!/usr/tmp

/root/\..* PERMS
!/root/.xauth*
/root   NORMAL

!/etc/mtab
!/etc/.*~

/etc/hosts$       NORMAL
/etc/host.conf$   NORMAL
/etc/hostname$    NORMAL
/etc/issue$       NORMAL
/etc/issue.net$   NORMAL
/etc/protocols$   NORMAL
/etc/services$    NORMAL
/etc/localtime$   NORMAL
/etc/alternatives NORMAL
/etc/mime.types$  NORMAL
/etc/terminfo     NORMAL
/etc/exports$     NORMAL
/etc/fstab$       NORMAL
/etc/passwd$      NORMAL
/etc/group$       NORMAL
/etc/gshadow$     NORMAL
/etc/shadow$      NORMAL
/etc/subgid$      NORMAL
/etc/subuid$      NORMAL
/etc/skel         NORMAL
/etc/sssd         NORMAL
/etc/swid         NORMAL
/etc/system-release-cpe$ NORMAL
/etc/tmux.conf$   NORMAL
/etc/xattr.conf$  NORMAL

/etc/firewalld    NORMAL
!/etc/NetworkManager/system-connections
/etc/NetworkManager NORMAL
/etc/networks$    NORMAL
/etc/dhcp         NORMAL
/etc/wpa_supplicant NORMAL
/etc/resolv.conf$ DATAONLY

/etc/login.defs$  NORMAL
/etc/libuser.conf$ NORMAL
/var/log/faillog$ PERMS
/var/log/lastlog$ PERMS
/var/run/faillock PERMS
/etc/pam.d        NORMAL
/etc/security     NORMAL
/etc/securetty$   NORMAL
/etc/polkit-1     NORMAL
/etc/sudo.conf$   NORMAL
/etc/sudoers$     NORMAL
/etc/sudoers.d    NORMAL

/etc/profile$     NORMAL
/etc/profile.d    NORMAL
/etc/bashrc$      NORMAL
/etc/bash_completion.d NORMAL
/etc/zprofile$    NORMAL
/etc/zshrc$       NORMAL
/etc/zlogin$      NORMAL
/etc/zlogout$     NORMAL
/etc/X11          NORMAL
/etc/shells$      NORMAL

/etc/dnf          NORMAL
/etc/yum.repos.d  NORMAL

/var/log/audit    PERMS
/etc/audit        NORMAL
/etc/libaudit.conf$ NORMAL
/etc/aide.conf$   NORMAL

# Explicit audit-tool entries for integrity monitoring and SCAP.
/usr/sbin/auditctl p+i+n+u+g+s+b+acl+xattrs+sha512
/usr/sbin/auditd p+i+n+u+g+s+b+acl+xattrs+sha512
/usr/sbin/ausearch p+i+n+u+g+s+b+acl+xattrs+sha512
/usr/sbin/aureport p+i+n+u+g+s+b+acl+xattrs+sha512
/usr/sbin/autrace p+i+n+u+g+s+b+acl+xattrs+sha512
/usr/sbin/augenrules p+i+n+u+g+s+b+acl+xattrs+sha512
/usr/sbin/rsyslogd p+i+n+u+g+s+b+acl+xattrs+sha512

/etc/rsyslog.conf$ NORMAL
/etc/rsyslog.d    NORMAL
/etc/logrotate.conf$ NORMAL
/etc/logrotate.d  NORMAL
/etc/systemd/journald.conf$ NORMAL

/var/log          LOG
/var/log/journal  LOG-n
/var/run/utmp     LOG

/etc/pkcs11       NORMAL
/etc/pki          NORMAL
/etc/ssl          NORMAL
/etc/certmonger   NORMAL
/var/lib/systemd/random-seed$ PERMS

/etc/systemd      NORMAL
/etc/sysconfig    NORMAL
/etc/rc.d         NORMAL
/etc/tmpfiles.d   NORMAL
/etc/machine-id$  NORMAL

/etc/default      NORMAL
/etc/grub.d       NORMAL
/etc/grub2.cfg$   NORMAL
/etc/dracut.conf$ NORMAL
/etc/dracut.conf.d NORMAL

/etc/ld.so.cache$ NORMAL
/etc/ld.so.conf$  NORMAL
/etc/ld.so.conf.d NORMAL
/etc/ld.so.preload$ NORMAL

/etc/sysctl.conf$ NORMAL
/etc/sysctl.d     NORMAL
/etc/modprobe.d   NORMAL
/etc/modules-load.d NORMAL
/etc/depmod.d     NORMAL
/etc/udev         NORMAL
/etc/crypttab$    NORMAL

/var/spool/at     CONTENT
/etc/at.allow$    CONTENT
/etc/at.deny$     CONTENT
/etc/anacrontab$  NORMAL
/etc/cron.allow$  NORMAL
/etc/cron.deny$   NORMAL
/etc/cron.d       NORMAL
/etc/cron.daily   NORMAL
/etc/cron.hourly  NORMAL
/etc/cron.monthly NORMAL
/etc/cron.weekly  NORMAL
/etc/crontab$     NORMAL
/var/spool/cron/root CONTENT

/etc/chrony.conf$ NORMAL
/etc/chrony.keys$ NORMAL

/etc/aliases$     NORMAL
/etc/aliases.db$  NORMAL
/etc/postfix      NORMAL

/etc/ssh/sshd_config$ NORMAL
/etc/ssh/ssh_config$ NORMAL

/etc/stunnel      NORMAL

/etc/vsftpd       CONTENT

/etc/cups         NORMAL
/etc/cupshelpers  NORMAL
/etc/avahi        NORMAL

/etc/httpd        NORMAL

/etc/named        NORMAL
/etc/named.conf$  NORMAL
/etc/named.iscdlv.key$ NORMAL
/etc/named.rfc1912.zones$ NORMAL
/etc/named.root.key$ NORMAL

/etc/xinetd.conf$ NORMAL
/etc/xinetd.d     NORMAL

/etc/ipsec.conf$  NORMAL
/etc/ipsec.secrets$ NORMAL
/etc/ipsec.d      NORMAL

/etc/usbguard     NORMAL

/etc              PERMS

!/var/log/sa
!/var/log/aide.log

!/var/log/httpd
!/boot/grub2/grubenv
EOF.aide

# AIDE creates a fresh baseline for each clone.
install -d -m 0750 /etc/aide.d

install -d -m 0700 /var/lib/aide /var/log/aide
cat << 'EOF.aide-init' > /usr/local/sbin/927-aide-init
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

cat << 'EOF.aide-check' > /usr/local/sbin/927-aide-check
#!/bin/bash
set -uo pipefail
umask 077
if [[ ! -s /var/lib/aide/aide.db.gz ]]; then
  /usr/bin/logger -p authpriv.err -t 927-aide 'AIDE check failed: baseline database is missing.'
  exit 1
fi
/usr/sbin/aide --check
result=${?}
if [[ ${result} -eq 0 ]]; then
  /usr/bin/logger -p authpriv.notice -t 927-aide 'AIDE check completed without detected changes.'
else
  /usr/bin/logger -p authpriv.warning -t 927-aide "AIDE check reported changes or an error (exit ${result}); inspect the service journal and /var/log/aide/aide.log."
fi
exit "${result}"
EOF.aide-check
chmod 0700 /usr/local/sbin/927-aide-check

cat << 'EOF.aide-init-service' > /etc/systemd/system/927-aide-init.service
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

cat << 'EOF.aide-check-service' > /etc/systemd/system/927-aide-check.service
[Unit]
Description=Check file integrity with AIDE
Requires=927-aide-init.service
After=927-aide-init.service

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/927-aide-check
TimeoutStartSec=infinity
EOF.aide-check-service

cat << 'EOF.aide-timer' > /etc/systemd/system/927-aide-check.timer
[Unit]
Description=Run the daily AIDE integrity check

[Timer]
OnCalendar=*-*-* 03:15:00
Persistent=true

[Install]
WantedBy=timers.target
EOF.aide-timer
systemctl enable 927-aide-init.service 927-aide-check.timer


# Audit
# Vulnerability IDs: V-271527, V-271528, V-271564, V-271565, V-278952, V-271536, V-271566, V-271540, V-271544, V-271546,
# V-271547, V-271548, V-271551, V-271534, V-271552, V-278952, V-271528, V-271570, V-271590, V-271529, V-271530, V-271531,
# V-271532, V-271533, V-271597, V-271579, V-271580, V-271603, V-271601, V-271600, V-271599, V-271582, V-271536, V-271536,
# V-271536, V-271536, V-271536, V-271540, V-271571, V-271565, V-27156, V-271560, V-271539, V-271538, V-271557, V-271558, 
# V-271559

# Audit rules are installed into the image; auditd loads them on first boot.
install -m 0600 /usr/share/audit/sample-rules/10-base-config.rules /etc/audit/rules.d/10-927-base.rules
install -m 0600 /usr/share/audit/sample-rules/30-stig.rules /etc/audit/rules.d/30-927-stig.rules

cat << 'EOF.auditd' > /etc/audit/rules.d/90-927-stig.rules
-a always,exit -F arch=b32 -S delete_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b64 -S delete_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S execve -C uid!=euid -F euid=0 -k setuid
-a always,exit -F arch=b64 -S execve -C uid!=euid -F euid=0 -k setuid
-a always,exit -F arch=b32 -S execve -C gid!=egid -F egid=0 -k setgid
-a always,exit -F arch=b64 -S execve -C gid!=egid -F egid=0 -k setgid
-a always,exit -F arch=b32 -S fremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S fremovexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S fremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S fremovexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S fsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S fsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S fsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S fsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S fsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S fsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S fsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S fsetxattr -F auid=0 -F 
-a always,exit -F arch=b64 -S finit_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S finit_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b64 -S init_module,finit_module,delete_module -F key=modules
-a always,exit -F arch=b32 -S init_module,finit_module,delete_module -F key=modules
-a always,exit -F arch=b64 -S init_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S init_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S lremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S lremovexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S lremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S lremovexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S lsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S lsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S lsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S lsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S lsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S lsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S lsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S lsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S mount,umount,umount2 -F auid>=1000 -F auid!=unset -F key=mounts
-a always,exit -F arch=b32 -S mount,umount,umount2 -F auid>=1000 -F auid!=unset -F key=mounts
-a always,exit -F arch=b32 -S removexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S removexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S removexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S removexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S unlink,unlinkat,rename,renameat,rmdir -F auid>=1000 -F auid!=unset -F key=delete
-a always,exit -F arch=b32 -S setxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S setxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S setxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S setxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S unlink,unlinkat,rename,renameat,rmdir -F auid>=1000 -F auid!=unset -F key=delete

-a always,exit -F path=/usr/bin/chacl -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/chcon -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/chsh -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/kmod -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/setfacl -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/ssh-agent -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged

-a always,exit -F path=/usr/libexec/openssh/ssh-keysign -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged

-a always,exit -F path=/usr/sbin/pam_timestamp_check -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/postdrop -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/postqueue -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/semanage -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/setsebool -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/setfiles -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/unix_chkpwd -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/unix_update -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/userhelper -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged

-w /etc/audit -p wa -k audit_config
-w /etc/cron.d -p wa -k cron
-w /etc/cron.d/ -p wa -k cronjobs
-w /var/log/faillock -p wa -k logins
-w /etc/group -p wa -k audit_rules_usergroup_modification
-w /etc/gshadow -p wa -k audit_rules_usergroup_modification
-w /etc/passwd -p wa -k audit_rules_usergroup_modification
-w /etc/security/opasswd -p wa -k audit_rules_usergroup_modification
-w /etc/shadow -p wa -k audit_rules_usergroup_modification
-w /etc/sudoers -p wa -k scope
-w /etc/sudoers.d -p wa -k scope
-w /etc/sudoers.d/ -p wa -k actions
-w /var/spool/cron -p wa -k cron
-w /var/log/lastlog -p wa -k logins
-w /var/log/tallylog -p wa -k logins

--loginuid-immutable
-f 2
EOF.auditd
chmod 0600 /etc/audit/rules.d/90-927-stig.rules


cat << 'EOF.audit-rules' > /etc/audit/audit.rules
-D
-b 8192
-f 1
--backlog_wait_time 60000

-a always,exit -F arch=b32 -S adjtimex,settimeofday,stime -F key=time-change
-a always,exit -F arch=b64 -S adjtimex,settimeofday -F key=time-change
-a always,exit -F arch=b32 -S chmod,fchmod,fchmodat -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S chmod,fchmod,fchmodat -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S chown,fchown,lchown,fchownat -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S clock_settime -F a0=0x0 -F key=time-change
-a always,exit -F arch=b64 -S clock_settime -F a0=0x0 -F key=time-change
-a always,exit -F arch=b32 -S delete_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b64 -S delete_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S execve -C uid!=euid -F euid=0 -k setuid
-a always,exit -F arch=b64 -S execve -C uid!=euid -F euid=0 -k setuid
-a always,exit -F arch=b32 -S execve -C gid!=egid -F egid=0 -k setgid
-a always,exit -F arch=b64 -S execve -C gid!=egid -F egid=0 -k setgid
-a always,exit -F arch=b64 -S finit_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S finit_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S fremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S fremovexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S fremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S fremovexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S fsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S fsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S fsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S fsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S fsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S fsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S fsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S fsetxattr -F auid=0 -F 
-a always,exit -F arch=b64 -S init_module,finit_module,delete_module -F key=modules
-a always,exit -F arch=b32 -S init_module,finit_module,delete_module -F key=modules
-a always,exit -F arch=b64 -S init_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S init_module -F auid>=1000 -F auid!=unset -F key=modules
-a always,exit -F arch=b32 -S lchown,fchown,chown,fchownat -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S lremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S lremovexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S lremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S lremovexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S lsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S lsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S lsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S lsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S lsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S lsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S lsetxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S lsetxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S mount,umount,umount2 -F auid>=1000 -F auid!=unset -F key=mounts
-a always,exit -F arch=b32 -S mount,umount,umount2 -F auid>=1000 -F auid!=unset -F key=mounts
-a always,exit -F arch=b32 -S mount -F auid>=1000 -F auid!=unset -F key=export
-a always,exit -F arch=b64 -S mount -F auid>=1000 -F auid!=unset -F key=export
-a always,exit -F arch=b32 -S open,creat,truncate,ftruncate,openat,openat2,open_by_handle_at -F exit=-EACCES -F auid>=1000 -F auid!=unset -F key=access
-a always,exit -F arch=b32 -S open,creat,truncate,ftruncate,openat,openat2,open_by_handle_at -F exit=-EPERM -F auid>=1000 -F auid!=unset -F key=access
-a always,exit -F arch=b64 -S open,truncate,ftruncate,creat,openat,openat2,open_by_handle_at -F exit=-EACCES -F auid>=1000 -F auid!=unset -F key=access
-a always,exit -F arch=b64 -S open,truncate,ftruncate,creat,openat,openat2,open_by_handle_at -F exit=-EPERM -F auid>=1000 -F auid!=unset -F key=access
-a always,exit -F arch=b32 -S removexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S removexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S removexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S removexattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S sethostname,setdomainname -F key=system-locale
-a always,exit -F arch=b64 -S sethostname,setdomainname -F key=system-locale
-a always,exit -F arch=b32 -S setxattr,lsetxattr,fsetxattr,removexattr,lremovexattr,fremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S setxattr,lsetxattr,fsetxattr,removexattr,lremovexattr,fremovexattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S unlink,unlinkat,rename,renameat -F auid>=1000 -F auid!=unset -F key=delete
-a always,exit -F arch=b64 -S unlink,unlinkat,rename,renameat -F auid>=1000 -F auid!=unset -F key=delete
-a always,exit -F arch=b64 -S unlink,unlinkat,rename,renameat,rmdir -F auid>=1000 -F auid!=unset -F key=delete
-a always,exit -F arch=b32 -S setxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b32 -S setxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b64 -S setxattr -F auid>=1000 -F auid!=unset -F key=perm_mod
-a always,exit -F arch=b64 -S setxattr -F auid=0 -F key=perm_mod
-a always,exit -F arch=b32 -S unlink,unlinkat,rename,renameat,rmdir -F auid>=1000 -F auid!=unset -F key=delete

-a always,exit -F arch=b32 -F dir=/etc/NetworkManager/ -F perm=wa -F key=system-locale
-a always,exit -F arch=b64 -F dir=/etc/NetworkManager/ -F perm=wa -F key=system-locale
-a always,exit -F arch=b32 -F dir=/etc/selinux/ -F perm=wa -F key=MAC-policy
-a always,exit -F arch=b64 -F dir=/etc/selinux/ -F perm=wa -F key=MAC-policy
-a always,exit -F arch=b32 -F dir=/etc/sudoers.d/ -F perm=wa -F key=actions
-a always,exit -F arch=b64 -F dir=/etc/sudoers.d/ -F perm=wa -F key=actions

-a always,exit -F arch=b32 -F path=/etc/group -F perm=wa -F key=identity
-a always,exit -F arch=b64 -F path=/etc/group -F perm=wa -F key=identity
-a always,exit -F arch=b32 -F path=/etc/localtime -F perm=wa -F key=time-change
-a always,exit -F arch=b64 -F path=/etc/localtime -F perm=wa -F key=time-change
-a always,exit -F arch=b32 -F path=/etc/gshadow -F perm=wa -F key=identity
-a always,exit -F arch=b64 -F path=/etc/gshadow -F perm=wa -F key=identity
-a always,exit -F arch=b32 -F path=/etc/hostname -F perm=wa -F key=system-locale
-a always,exit -F arch=b64 -F path=/etc/hostname -F perm=wa -F key=system-locale
-a always,exit -F arch=b32 -F path=/etc/hosts -F perm=wa -F key=system-locale
-a always,exit -F arch=b64 -F path=/etc/hosts -F perm=wa -F key=system-locale
-a always,exit -F arch=b32 -F path=/etc/issue -F perm=wa -F key=system-locale
-a always,exit -F arch=b64 -F path=/etc/issue -F perm=wa -F key=system-locale
-a always,exit -F arch=b32 -F path=/etc/issue.net -F perm=wa -F key=system-locale
-a always,exit -F arch=b64 -F path=/etc/issue.net -F perm=wa -F key=system-locale
-a always,exit -F arch=b32 -F path=/etc/passwd -F perm=wa -F key=identity
-a always,exit -F arch=b64 -F path=/etc/passwd -F perm=wa -F key=identity
-a always,exit -F arch=b32 -F path=/etc/security/opasswd -F perm=wa -F key=identity
-a always,exit -F arch=b64 -F path=/etc/security/opasswd -F perm=wa -F key=identity
-a always,exit -F arch=b32 -F path=/etc/shadow -F perm=wa -F key=identity
-a always,exit -F arch=b64 -F path=/etc/shadow -F perm=wa -F key=identity
-a always,exit -F arch=b32 -F path=/etc/sudoers -F perm=wa -F key=actions
-a always,exit -F arch=b64 -F path=/etc/sudoers -F perm=wa -F key=actions

-a always,exit -F arch=b32 -F path=/usr/bin/pkexec -F perm=x -F key=maybe-escalation
-a always,exit -F arch=b64 -F path=/usr/bin/pkexec -F perm=x -F key=maybe-escalation
-a always,exit -F arch=b32 -F path=/usr/bin/systemd-run -F perm=x -F auid!=unset -F key=maybe-escalation
-a always,exit -F arch=b64 -F path=/usr/bin/systemd-run -F perm=x -F auid!=unset -F key=maybe-escalation

-a always,exit -F path=/usr/bin/chacl -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/chcon -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/chsh -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/kmod -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/setfacl -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/ssh-agent -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged

-a always,exit -F path=/usr/libexec/openssh/ssh-keysign -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged

-a always,exit -F path=/usr/bin/chsh -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/chage -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/crontab -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/gpasswd -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/mount -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/newgrp -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/passwd -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/su -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/sudo -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/sudoedit -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/bin/umount -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged

-a always,exit -F path=/usr/sbin/init -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/insmod -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/modprobe -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/pam_timestamp_check -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/postqueue -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/postdrop -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/poweroff -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/reboot -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/rmmod -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/semanage -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/setfiles -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/setsebool -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/shutdown -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/unix_chkpwd -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/unix_update -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/userhelper -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged
-a always,exit -F path=/usr/sbin/usermod -F perm=x -F auid>=1000 -F auid!=unset -F key=privileged

-w /etc/audit -p wa -k audit_config
-w /etc/cron.d -p wa -k cron
-w /etc/cron.d/ -p wa -k cronjobs
-w /var/log/faillock -p wa -k logins
-w /etc/group -p wa -k audit_rules_usergroup_modification
-w /etc/gshadow -p wa -k audit_rules_usergroup_modification
-w /etc/passwd -p wa -k audit_rules_usergroup_modification
-w /etc/security/opasswd -p wa -k audit_rules_usergroup_modification
-w /etc/shadow -p wa -k audit_rules_usergroup_modification
-w /etc/sudoers -p wa -k scope
-w /etc/sudoers.d -p wa -k scope
-w /etc/sudoers.d/ -p wa -k actions
-w /var/spool/cron -p wa -k cron
-w /var/log/lastlog -p wa -k logins
-w /var/log/tallylog -p wa -k logins

--loginuid-immutable
--backlog_wait_time 60000
-e 2
EOF.audit-rules


cat << 'EOF.audit' > /etc/audit/auditd.conf
local_events = yes
write_logs = yes
log_file = /var/log/audit/audit.log
log_group = root
log_format = ENRICHED
flush = INCREMENTAL_ASYNC
freq = 100
max_log_file = 8
num_logs = 5
priority_boost = 4
name_format = fqd
##name = mydomain
max_log_file_action = ROTATE
space_left = 25%
space_left_action = email
verify_email = yes
action_mail_acct = root
admin_space_left = 5%
admin_space_left_action = single
disk_full_action = single
disk_error_action = single
use_libwrap = yes
##tcp_listen_port = 60
tcp_listen_queue = 5
tcp_max_per_addr = 1
##tcp_client_ports = 1024-65535
tcp_client_max_idle = 0
transport = TCP
krb5_principal = auditd
##krb5_key_file = /etc/audit/audit.key
distribute_network = no
q_depth = 2000
overflow_action = SYSLOG
max_restarts = 10
plugin_dir = /etc/audit/plugins.d
end_of_event_timeout = 2
EOF.audit

cat << 'EOF.audit-syslog' > /etc/audit/plugins.d/syslog.conf
active = yes
direction = out
path = /sbin/audisp-syslog
type = always 
args = LOG_INFO
format = string
EOF.audit-syslog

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


# Authselect
# Vulnerability IDs: V-271611, V-271614, V-271625, V-271626, V-271837, V-271838

authselect_profile=927_stig
authselect_profile_name='927 Stig authentication profile'

# authselect
authselect create-profile ${authselect_profile} -b sssd
printf '%s\n' "${authselect_profile_name}" > /etc/authselect/custom/${authselect_profile}/README

cat << 'EOF.authselect.password-auth' > /etc/authselect/custom/${authselect_profile}/password-auth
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

cat << 'EOF.authselect.system-auth' > /etc/authselect/custom/${authselect_profile}/system-auth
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


# Chrony
# Vulnerability IDs: V-271697, V-271697, V-271699, V-271698

# Keep cloned systems synchronized with publicly available NTP servers.
cat << 'EOF.chrony' > /etc/chrony.conf
cmdport 0
# pool 2.pool.ntp.org iburst
server 2.pool.ntp.org iburst maxpoll 16
sourcedir /run/chrony-dhcp
driftfile /var/lib/chrony/drift
makestep 1.0 3
rtcsync
port 0
keyfile /etc/chrony.keys
ntsdumpdir /var/lib/chrony
leapsectz right/UTC
logdir /var/log/chrony
EOF.chrony

cat << 'EOF.chrony-systemd' > /usr/lib/systemd/system/chrony-wait.service
[Unit]
Description=Wait for chrony to synchronize system clock
Documentation=man:chronyc(1)
After=chronyd.service
Requires=chronyd.service
Before=time-sync.target
Wants=time-sync.target

[Service]
Type=oneshot
# Wait for chronyd to update the clock and the remaining
# correction to be less than 0.1 seconds
ExecStart=/usr/bin/chronyc waitsync 0 0.1 0.0 1
# Wait for at most 3 minutes
TimeoutStartSec=180
RemainAfterExit=yes
StandardOutput=null

CapabilityBoundingSet=
DevicePolicy=closed
#DynamicUser=yes
IPAddressAllow=localhost
IPAddressDeny=any
LockPersonality=yes
MemoryDenyWriteExecute=yes
PrivateDevices=yes
PrivateUsers=yes
ProtectClock=yes
ProtectControlGroups=yes
ProtectHome=yes
ProtectHostname=yes
ProtectKernelLogs=yes
ProtectKernelModules=yes
ProtectKernelTunables=yes
ProtectProc=invisible
ProtectSystem=strict
RestrictAddressFamilies=AF_INET AF_INET6
RestrictNamespaces=yes
RestrictRealtime=yes
SystemCallArchitectures=native
SystemCallFilter=@system-service
SystemCallFilter=~@privileged @resources
UMask=0777

[Install]
WantedBy=multi-user.target
EOF.chrony-systemd


mkdir -p /etc/systemd/system/chrony-wait.service.d

cat << 'EOF.chrony-wait' > /etc/systemd/system/chrony-wait.service.d/927-local-socket.conf
[Service]
ExecStart=
ExecStart=/usr/bin/chronyc -h /run/chrony/chronyd.sock waitsync 0 0.1 0.0 1
RestrictAddressFamilies=
RestrictAddressFamilies=AF_UNIX
EOF.chrony-wait

systemctl daemon-reload


# Cloud-init and QEMU guest agent
# Vulnerability IDs: None identified

# Enable first-boot provisioning and Proxmox guest reporting in every clone.
systemctl enable cloud-init-local.service cloud-init.service cloud-config.service cloud-final.service qemu-guest-agent.service

# Reset cloud-init state and machine identity without starting another boot.
cloud-init clean --logs --machine-id --seed


# Cron
# Vulnerability IDs: V-271827, V-271830

# cron
chmod 700 /etc/cron.d
chmod 700 /etc/cron.daily
chmod 700 /etc/cron.hourly
chmod 700 /etc/cron.monthly
chmod 700 /etc/cron.weekly
chmod 600 /etc/crontab


# Faillock
# Vulnerability IDs: V-271754, V-271755, V-271836, V-271839, V-271840, V-271841, V-271842

# faillock
cat << 'EOF.faillock' > /etc/security/faillock.conf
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


# File systems
# Vulnerability IDs: None identified

grep -E "^tmpfs[[:space:]]+/dev/shm" /etc/fstab || echo 'tmpfs  /dev/shm  tmpfs  defaults,nodev,nosuid,noexec,mode=1777  0  0' >> /etc/fstab


# Kdump
# Vulnerability IDs: None identified

# kdump
systemctl mask --now kdump.service


# Kernel modules
# Vulnerability IDs: V-271443, V-271444, V-271445, V-271446, V-271447, V-271448, V-271449, V-271450

# V-271443 through V-271447: disable unused protocol and FireWire modules.
cat << 'EOF.uncommon-protocols' > /etc/modprobe.d/927-uncommon-protocols.conf
install atm /bin/false
blacklist atm
install can /bin/false
blacklist can
install firewire-core /bin/false
blacklist firewire-core
install sctp /bin/false
blacklist sctp
install tipc /bin/false
blacklist tipc
install bluetooth /bin/false
blacklist bluetooth
install cramfs /bin/false
blacklist cramfs
install usb-storage /bin/false
blacklist usb-storage
EOF.uncommon-protocols
chmod 0644 /etc/modprobe.d/927-uncommon-protocols.conf

# grub
# V-271451, V-271735, V-271577, V-271592
cat << 'EOF.grub' > /etc/default/grub
GRUB_TIMEOUT=5
GRUB_DISTRIBUTOR="$(sed 's, release .*$,,g' /etc/system-release)"
GRUB_DEFAULT=saved
GRUB_DISABLE_SUBMENU=true
GRUB_TERMINAL="serial console"V-271592
GRUB_SERIAL_COMMAND="serial --speed=115200"
GRUB_CMDLINE_LINUX="crashkernel=1G-64G:448M,64G-:512M boot=UUID=4aa33a9c-ce12-4230-b3ed-f87077653327 resume=/dev/mapper/system-swap rd.luks.uuid=luks-90d83417-1a21-43d2-811e-f7c56182813e rd.lvm.lv=system/root rd.lvm.lv=system/swap console=ttyS0,115200 fips=1 pti=on vsyscall=none page_poison=1 slub_debug=P audit=1 audit_backlog_limit=8192"
GRUB_DISABLE_RECOVERY="true"
GRUB_ENABLE_BLSCFG=true
EOF.grub

sed -i 's/\(set superusers=\).*/\1"9grub"/g' /etc/grub.d/01_users
sed -i 's/^\([[:space:]]*password_pbkdf2[[:space:]]\+\)root\([[:space:]]\)/\19grub\2/' /etc/grub.d/01_users
sed -i 's/\(set superusers=\).*/\1"9grub"/g' /boot/grub2/grub.cfg
sed -i 's/^\([[:space:]]*password_pbkdf2[[:space:]]\+\)root\([[:space:]]\)/\19grub\2/' /boot/grub2/grub.cfg
grubby --update-kernel=ALL --args="pti=on vsyscall=none page_poison=1 slub_debug=P audit=1 audit_backlog_limit=8192"

# Kernel sysctl
# Vulnerability IDs: V-271745, V-271746, V-271749, V-271761, V-271865, V-271866, V-271867, V-271868, V-271870, V-271871, V-271872, V-271873, V-271874, V-271877, V-271879, V-271880, V-271881, V-271883, V-271884, V-271728, V-271766, V-271768, V-271768

# Persistent hardening for minimal-lab guests that do not route traffic.
cat << 'EOF.sysctl' > /etc/sysctl.d/99-927-stig.conf
net.ipv4.conf.all.forwarding = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv4.ip_forward = 0
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.icmp_ignore_bogus_error_responses = 1
net.ipv4.tcp_syncookies = 1
net.ipv6.conf.all.accept_ra = 0
net.ipv6.conf.default.accept_ra = 0
net.ipv6.conf.all.accept_source_route = 0
net.ipv6.conf.default.accept_source_route = 0
net.ipv6.conf.all.forwarding = 0
kernel.dmesg_restrict = 1
kernel.perf_event_paranoid = 2
kernel.yama.ptrace_scope = 1
kernel.randomize_va_space = 2
kernel.core_pattern = |/bin/false
kernel.kexec_load_disabled = 1
net.core.bpf_jit_harden = 2
user.max_user_namespaces = 0
EOF.sysctl
chmod 0644 /etc/sysctl.d/99-927-stig.conf


# Login banner
# Vulnerability IDs: V-271455 (exception), V-271487 (open)

# V-271455: 927 is not a U.S. Government system; see the STIG exception.
cat << 'EOF.issue' > /etc/issue

   █████╗ ██████╗ ███████╗
  ██╔══██╗╚════██╗╚════██║
  ╚██████║ █████╔╝    ██╔╝
   ╚═══██║██╔═══╝    ██╔╝ 
   █████╔╝███████╗   ██║  
   ╚════╝ ╚══════╝   ╚═╝  
                        
       927 TECHNOLOGY

  Authorized access only. Use of this system may be monitored and logged.
  Users should have no expectation of privacy when using this system.
  Unauthorized access or activity is prohibited.


EOF.issue


# Login defaults
# Vulnerability IDs: V-271696

# logindefs
cat << 'EOF.logindefs' > /etc/login.defs
MAIL_DIR                                /var/spool/mail
UMASK                                   077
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


# LUKS and TPM
# Vulnerability IDs: None identified

# write luks password to file
# this will be replaced later with a secret service lookup

mkdir -p /usr/local/etc/927/luks
printf '%s' '1qaz2wsx!QAZ@WSX' > /usr/local/etc/927/luks/dev_sda2

luks_device=/dev/sda2
passphrase_file=/usr/local/etc/927/luks/dev_sda2

clevis luks bind -y -k "${passphrase_file}" \
  -d "${luks_device}" tpm2 '{}'


# PAM su
# Vulnerability IDs: V-271723

# pam - su
cat << 'EOF.pam-su' > /etc/pam.d/su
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


# Password aging
# Vulnerability IDs: V-271630, V-271632

# pwage
for user in $( cat /etc/passwd | grep /bin/bash$ | awk -F":" '{print $1}' ); do
  chage -M 60 ${user}
  chage -m 1 ${user}
done


# Password history
# Vulnerability IDs: None identified

# pwhistory
cat << 'EOF.pwhistory' > /etc/security/pwhistory.conf
enforce_for_root

remember = 5
EOF.pwhistory


# Password quality
# Vulnerability IDs: V-271612, V-271613, V-271615, V-271616, V-271617, V-271618, V-271619, V-271620, V-271621, V-271633, V-271636, V-271637

# pwquality
cat << 'EOF.pwquality' > /etc/security/pwquality.conf.d/927.conf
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


# rootfiles
# 
cat << 'EOF.rootfiles' > /etc/tmpfiles.d/927.conf
C /root/.bash_logout   600 root root - /usr/share/rootfiles/.bash_logout
C /root/.bash_profile  600 root root - /usr/share/rootfiles/.bash_profile
C /root/.bashrc        600 root root - /usr/share/rootfiles/.bashrc
C /root/.cshrc         600 root root - /usr/share/rootfiles/.cshrc
C /root/.tcshrc        600 root root - /usr/share/rootfiles/.tcshrc
EOF.rootfiles


# Shell environment
# Vulnerability IDs: V-271693, V-271695

# System-wide shell startup files based on the Oracle Linux 9 image.
cat << 'EOF.profile' > /etc/profile
# /etc/profile

# System wide environment and startup programs, for login setup
# Functions and aliases go in /etc/bashrc

# It's NOT a good idea to change this file unless you know what you
# are doing. It's much better to create a custom.sh shell script in
# /etc/profile.d/ to make custom changes to your environment, as this
# will prevent the need for merging in future updates.

pathmunge () {
    case ":${PATH}:" in
        *:"${1}":*)
            ;;
        *)
            if [ "${2}" = "after" ] ; then
                PATH=${PATH}:${1}
            else
                PATH=${1}:${PATH}
            fi
    esac
}


if [ -x /usr/bin/id ]; then
    if [ -z "${EUID}" ]; then
        # ksh workaround
        EUID=`/usr/bin/id -u`
        UID=`/usr/bin/id -ru`
    fi
    USER="`/usr/bin/id -un`"
    LOGNAME=${USER}
    MAIL="/var/spool/mail/${USER}"
fi

# Path manipulation
if [ "${EUID}" = "0" ]; then
    pathmunge /usr/sbin
    pathmunge /usr/local/sbin
else
    pathmunge /usr/local/sbin after
    pathmunge /usr/sbin after
fi

HOSTNAME=$(/usr/bin/hostnamectl --transient 2>/dev/null) || \
HOSTNAME=$(/usr/bin/hostname 2>/dev/null) || \
HOSTNAME=$(/usr/bin/uname -n)

HISTSIZE=1000
if [ "${HISTCONTROL}" = "ignorespace" ] ; then
    export HISTCONTROL=ignoreboth
else
    export HISTCONTROL=ignoredups
fi

export PATH USER LOGNAME MAIL HOSTNAME HISTSIZE HISTCONTROL

for i in /etc/profile.d/*.sh /etc/profile.d/sh.local ; do
    if [ -r "${i}" ]; then
        if [ "${-#*i}" != "${-}" ]; then
            . "${i}"
        else
            . "${i}" >/dev/null
        fi
    fi
done

unset i
unset -f pathmunge

if [ -n "${BASH_VERSION-}" ] ; then
        if [ -f /etc/bashrc ] ; then
                # Bash login shells run only /etc/profile
                # Bash non-login shells run only /etc/bashrc
                # Check for double sourcing is done in /etc/bashrc.
                . /etc/bashrc
       fi
fi

# Apply the system default after sourcing shell startup files.
umask 077
EOF.profile
chmod 0644 /etc/profile

cat << 'EOF.bashrc' > /etc/bashrc
# /etc/bashrc

# System wide functions and aliases
# Environment stuff goes in /etc/profile

# It's NOT a good idea to change this file unless you know what you
# are doing. It's much better to create a custom.sh shell script in
# /etc/profile.d/ to make custom changes to your environment, as this
# will prevent the need for merging in future updates.

# Prevent doublesourcing
if [ -z "${BASHRCSOURCED}" ]; then
  BASHRCSOURCED="Y"

  # are we an interactive shell?
  if [ "${PS1}" ]; then
    if [ -z "${PROMPT_COMMAND}" ]; then
      case ${TERM} in
      xterm*|vte*)
        if [ -e /etc/sysconfig/bash-prompt-xterm ]; then
            PROMPT_COMMAND=/etc/sysconfig/bash-prompt-xterm
        else
            PROMPT_COMMAND='printf "\033]0;%s@%s:%s\007" "${USER}" "${HOSTNAME%%.*}" "${PWD/#${HOME}/\~}"'
        fi
        ;;
      screen*)
        if [ -e /etc/sysconfig/bash-prompt-screen ]; then
            PROMPT_COMMAND=/etc/sysconfig/bash-prompt-screen
        else
            PROMPT_COMMAND='printf "\033k%s@%s:%s\033\\" "${USER}" "${HOSTNAME%%.*}" "${PWD/#${HOME}/\~}"'
        fi
        ;;
      *)
        [ -e /etc/sysconfig/bash-prompt-default ] && PROMPT_COMMAND=/etc/sysconfig/bash-prompt-default
        ;;
      esac
    fi
    # Turn on parallel history
    shopt -s histappend
    history -a
    # Turn on checkwinsize
    shopt -s checkwinsize
    [ "${PS1}" = "\\s-\\v\\\$ " ] && PS1="[\u@\h \W]\\$ "
    # You might want to have e.g. tty in prompt (e.g. more virtual machines)
    # and console windows
    # If you want to do so, just add e.g.
    # if [ "${PS1}" ]; then
    #   PS1="[\u@\h:\l \W]\\$ "
    # fi
    # to your custom modification shell script in /etc/profile.d/ directory
  fi

  if ! shopt -q login_shell ; then # We're not a login shell
    # Need to redefine pathmunge, it gets undefined at the end of /etc/profile
    pathmunge () {
        case ":${PATH}:" in
            *:"${1}":*)
                ;;
            *)
                if [ "${2}" = "after" ] ; then
                    PATH=${PATH}:${1}
                else
                    PATH=${1}:${PATH}
                fi
        esac
    }

    # Apply the system default for non-login Bash shells.
    umask 077

    SHELL=/bin/bash
    # Only display echos from profile.d scripts if we are no login shell
    # and interactive - otherwise just process them to set envvars
    for i in /etc/profile.d/*.sh; do
        if [ -r "${i}" ]; then
            if [ "${PS1}" ]; then
                . "${i}"
            else
                . "${i}" >/dev/null
            fi
        fi
    done

    unset i
    unset -f pathmunge
  fi

fi
# vim:ts=4:sw=4
EOF.bashrc
chmod 0644 /etc/bashrc

cat << 'EOF.tmout' > /etc/profile.d/927-tmout.sh
# End idle interactive Bash sessions after 15 minutes.
if [ -n "${BASH_VERSION-}" ]; then
  if ! declare -p TMOUT 2>/dev/null | grep -q '^declare -[^ ]*r'; then
    declare -xr TMOUT=900
  fi
fi
EOF.tmout
chmod 0644 /etc/profile.d/927-tmout.sh

# security
# V-271753
cat << 'EOF.security' > /etc/security/limits.conf
* hard maxlogins 10
EOF.security


# rysylog
# V271851
echo "auth.*;authpriv.* /var/log/secure daemon.* /var/log/messages" >> /etc/rsyslog.conf

# SSH
# Vulnerability IDs: V-271487 (open), V-271703, V-271704, V-271705, V-271706, V-271708, V-271709, V-271710, V-271711, V-271712, V-271713, V-271714, V-271715, V-271716, V-271718, V-271720, V-271721, V-271713, V-271704

# Display the same 927 notice before SSH authentication.
cp /etc/issue /etc/issue.net
chmod 0644 /etc/issue /etc/issue.net
# mkdir -p /etc/ssh/sshd_config.d
# printf '%s\n' 'Banner /etc/issue.net' > /etc/ssh/sshd_config.d/01-banner.conf
# chmod 0644 /etc/ssh/sshd_config.d/01-banner.conf


cat << 'EOF.sshd' >> /etc/ssh/sshd.conf
ClientAliveCountMax 1
ClientAliveInterval 180
Compression no
EOF.sshd


# Explicit SSH defaults; role-specific configuration must preserve these controls.
cat << 'EOF.sshd-stig' > /etc/ssh/sshd_config.d/00-927-stig.conf
Banner /etc/issue.net
ClientAliveCountMax 1
ClientAliveInterval 180
Compression no
GSSAPIAuthentication no
HostbasedAuthentication no
IgnoreRhosts yes
IgnoreUserKnownHosts yes
KerberosAuthentication no
LogLevel VERBOSE
PermitEmptyPasswords no
PermitRootLogin no
PermitUserEnvironment no
PrintLastLog yes
PubkeyAuthentication yes
RekeyLimit 1G 1h
StrictModes yes
X11Forwarding no
X11UseLocalhost yes
EOF.sshd-stig
chmod 0600 /etc/ssh/sshd_config.d/00-927-stig.conf

# remove x11forward from redhat config
sed -i 's/X11Forwarding\ yes/X11Forwarding\ no/g' /etc/ssh/sshd_config.d/50-redhat.conf
sed -i 's/GSSAPIAuthentication\ yes/GSSAPIAuthentication\ no/g' /etc/ssh/sshd_config.d/50-redhat.conf

# Each clone must generate its own SSH host keys on first boot.
rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub

# Systemd
# Vulnerability IDs: V-271742, V-271751, V-271752

systemctl mask --force debug-shell.service ctrl-alt-del.target

# systemd
cat << 'EOF.systemd-system' > /etc/systemd/system.conf
CtrlAltDelBurstAction=none
EOF.systemd-system

# users
# V-271849 V-271782 V-271784 
cat << 'EOF.useradd' >> /etc/default/useradd
# useradd defaults file
CREATE_MAIL_SPOOL=yes
EXPIRE=
GROUP=100
HOME=/home
INACTIVE=35
SHELL=/bin/bash
INACTIVE=-1
SKEL=/etc/skel
EOF.useradd


for file in .bash_profile .bashrc .cshrc; do
  if [[ -f /root/${file} ]]; then
    chmod u-s,g-wxs,o= "/root/${file}"
  fi
done

# Restrict shell initialization files before they are copied to new homes.
for file in .bash_login .bash_logout .bash_profile .bashrc .cshrc .kshrc \
  .login .profile .tcshrc .zlogin .zprofile .zshenv .zshrc; do
  if [[ -f /etc/skel/${file} && ! -L /etc/skel/${file} ]]; then
    chmod 0600 "/etc/skel/${file}"
  fi
done

# sudo
#v-271722
cat << 'EOF.sudoers' > /etc/sudoers
Defaults    !visiblepw
Defaults    !rootpw
Defaults    !runaspw
Defaults    !targetpw
Defaults    always_set_home
Defaults    match_group_by_gid
Defaults    always_query_group_plugin
Defaults    env_reset
Defaults    env_keep =  "COLORS DISPLAY HOSTNAME HISTSIZE KDEDIR LS_COLORS"
Defaults    env_keep += "MAIL PS1 PS2 QTDIR USERNAME LANG LC_ADDRESS LC_CTYPE"
Defaults    env_keep += "LC_COLLATE LC_IDENTIFICATION LC_MEASUREMENT LC_MESSAGES"
Defaults    env_keep += "LC_MONETARY LC_NAME LC_NUMERIC LC_PAPER LC_TELEPHONE"
Defaults    env_keep += "LC_TIME LC_ALL LANGUAGE LINGUAS _XKB_CHARSET XAUTHORITY"
Defaults    secure_path = /sbin:/bin:/usr/sbin:/usr/bin
Defaults    timestamp_timeout = 5

root	  ALL=(ALL) ALL
%wheel	ALL=(ALL) ALL
EOF.sudoers


# V-284946
cat << 'EOF.sudoers-sysadmin' > /etc/sudoers.d/sysadmin
Defaults    !visiblepw
Defaults    !rootpw
Defaults    !runaspw
Defaults    !targetpw
Defaults    timestamp_tmieout = 5

%wheel  ALL=(ALL)       TYPE=sysadm_t ROLE=sysadm_r   ALL
EOF.sudoers-sysadmin

# usbguard
# V-271700
cat << 'EOF.usbguard' > /etc/usbguard/usbguard-daemon.conf
RuleFile=/etc/usbguard/rules.conf
RuleFolder=/etc/usbguard/rules.d/
ImplicitPolicyTarget=block
PresentDevicePolicy=apply-policy
PresentControllerPolicy=keep
InsertedDevicePolicy=apply-policy
RestoreControllerDeviceState=false
DeviceManagerBackend=uevent
IPCAllowedUsers=root
IPCAllowedGroups=wheel
IPCAccessControlFiles=/etc/usbguard/IPCAccessControl.d/
DeviceRulesWithPort=false
AuditBackend=LinuxAudit
AuditFilePath=/var/log/usbguard/usbguard-audit.log
EOF.usbguard

usbguard generate-policy --no-hash > /etc/usbguard/rules.conf

# yum
# V-271523
cat << 'EOF.yum' > /etc/yum.conf
[main]
best=True
clean_requirements_on_remove=True
gpgcheck=1
localpkg_gpgcheck = 1
installonly_limit=3
skip_if_unavailable=False
EOF.yum

# Template finalization
# Vulnerability IDs: V-271454

# Carry installer FIPS mode into the installed boot entries and initramfs.
if grep -qw 'fips=1' /proc/cmdline; then
  cat << 'EOF.dracut-fips' > /etc/dracut.conf.d/40-927-fips.conf
add_dracutmodules+=" fips clevis clevis-pin-tpm2 "
EOF.dracut-fips
  grubby --update-kernel=ALL --args="fips=1"
fi

dracut -fv --regenerate-all
clevis luks list -d "${luks_device}"