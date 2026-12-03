#!/bin/sh
set -eu

apk add --no-cache iproute2 openssh-server rsync shadow

# Make the Linux router the default gateway for replies to other subnets.
ip route replace default via 192.168.20.254

# Create groups. The || true makes this startup script safe on container restarts.
addgroup -S itdepartment 2>/dev/null || true
addgroup -S finance 2>/dev/null || true
addgroup -S employees 2>/dev/null || true

# Create users only if they do not already exist.
id itadmin >/dev/null 2>&1 || adduser -D -s /bin/sh itadmin
id financeuser >/dev/null 2>&1 || adduser -D -s /bin/sh financeuser
id employee >/dev/null 2>&1 || adduser -D -s /bin/sh employee

# DEMO PASSWORDS ONLY. Change these for your own lab and never reuse real passwords.
printf '%s\n' 'itadmin:LabOnly-IT-123!' | chpasswd
printf '%s\n' 'financeuser:LabOnly-Finance-123!' | chpasswd
printf '%s\n' 'employee:LabOnly-Employee-123!' | chpasswd

# Add users to their department and shared-access groups.
addgroup itadmin itdepartment 2>/dev/null || true
addgroup financeuser finance 2>/dev/null || true
addgroup itadmin employees 2>/dev/null || true
addgroup financeuser employees 2>/dev/null || true
addgroup employee employees 2>/dev/null || true

# Prepare shared company storage and set folder permissions.
mkdir -p /run/sshd /var/empty
mkdir -p /srv/company/IT /srv/company/Finance /srv/company/Shared

chown itadmin:itdepartment /srv/company/IT
chmod 2770 /srv/company/IT

chown financeuser:finance /srv/company/Finance
chmod 2770 /srv/company/Finance

chown root:employees /srv/company/Shared
chmod 2775 /srv/company/Shared

# Generate SSH host keys and run the SSH daemon in the foreground.
ssh-keygen -A
exec /usr/sbin/sshd -D -e \
  -o PasswordAuthentication=yes \
  -o PermitRootLogin=no
