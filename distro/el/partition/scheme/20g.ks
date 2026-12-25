# Disk partitioning information
part /boot              --fstype="xfs"      --size=1024     --ondisk=sda  --fsoptions="defaults,nodev,nosuid"
part pv.01              --fstype="lvmpv"    --size=19440    --ondisk=sda --encrypted --luks-version=luks2 --passphrase="1qaz2wsx!QAZ@WSX"

#volume group system
volgroup system         --pesize=4096 pv.01
logvol /home            --fstype="xfs"      --size=512    --name=home             --vgname=system --fsoptions="defaults,nodev,nosuid,noexec"
logvol /                --fstype="xfs"      --size=8192   --name=root             --vgname=system
logvol /var             --fstype="xfs"      --size=3072   --name=var              --vgname=system --fsoptions="defaults,nodev"
logvol /var/log         --fstype="xfs"      --size=2048   --name=var_log          --vgname=system --fsoptions="defaults,nodev,nosuid,noexec"
logvol swap             --fstype="swap"     --size=1024   --name=swap             --vgname=system
logvol /tmp             --fstype="xfs"      --size=512    --name=tmp              --vgname=system --fsoptions="defaults,nodev,nosuid,noexec"
logvol /var/log/audit   --fstype="xfs"      --size=1024   --name=var_log_audit    --vgname=system --fsoptions="defaults,nodev,nosuid,noexec"
logvol /var/tmp         --fstype="xfs"      --size=1024   --name=var_tmp          --vgname=system --fsoptions="defaults,nodev,nosuid,noexec"