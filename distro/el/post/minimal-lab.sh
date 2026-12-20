#!/bin/bash
set -euo pipefail

# Enable first-boot provisioning and Proxmox guest reporting in every clone.
systemctl enable cloud-init-local.service cloud-init.service cloud-config.service cloud-final.service qemu-guest-agent.service

# Reset cloud-init state and machine identity without starting another boot.
cloud-init clean --logs --machine-id --seed

# Each clone must generate its own SSH host keys on first boot.
rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub
