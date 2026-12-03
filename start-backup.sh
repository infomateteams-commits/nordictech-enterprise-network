#!/bin/sh
set -eu

apk add --no-cache iproute2 bash rsync dcron
ip route replace default via 192.168.20.254
mkdir -p /backup /logs
: > /logs/backup.log

# Run backup.sh automatically every five minutes.
printf '%s\n' '*/5 * * * * /bin/bash /scripts/backup.sh' > /tmp/nordictech-backup-cron
crontab /tmp/nordictech-backup-cron

# Keep cron in the foreground so Docker can monitor the container.
exec crond -f -l 8
