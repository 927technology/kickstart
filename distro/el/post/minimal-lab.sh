#!/bin/bash
set -euo pipefail

# Enable first-boot provisioning and Proxmox guest reporting in every clone.
systemctl enable cloud-init-local.service cloud-init.service cloud-config.service cloud-final.service qemu-guest-agent.service

# Reset cloud-init state and machine identity without starting another boot.
cloud-init clean --logs --machine-id --seed

# Each clone must generate its own SSH host keys on first boot.
rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub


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