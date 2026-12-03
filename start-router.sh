#!/bin/sh
set -eu

# Install router utilities and nftables inside the router container.
apk add --no-cache iproute2 iputils nftables

# Disable reverse-path filtering on all router interfaces.
# This avoids strict source-route checks on a multi-homed router.
for sysctl_file in /proc/sys/net/ipv4/conf/*/rp_filter; do
  echo 0 > "$sysctl_file"
done

# Validate and load the firewall rules.
nft -c -f /etc/nftables.conf
nft -f /etc/nftables.conf

echo "NordicTech router is ready. IPv4 forwarding: $(cat /proc/sys/net/ipv4/ip_forward)"
exec sleep infinity
