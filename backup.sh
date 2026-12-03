#!/bin/bash
set -Eeuo pipefail

SOURCE_DIR="/data/"
BACKUP_ROOT="/backup"
LOG_FILE="/logs/backup.log"
TIMESTAMP="$(date +'%Y%m%d_%H%M%S')"
DESTINATION="${BACKUP_ROOT}/${TIMESTAMP}"

mkdir -p "$DESTINATION"

{
    echo "========================================"
    echo "Backup started: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Source: ${SOURCE_DIR}"
    echo "Destination: ${DESTINATION}"

    if rsync -a --human-readable --stats "$SOURCE_DIR" "$DESTINATION/"; then
        echo "STATUS: SUCCESS"
    else
        echo "STATUS: FAILED"
        exit 1
    fi

    echo "Backup finished: $(date '+%Y-%m-%d %H:%M:%S')"
} >> "$LOG_FILE" 2>&1
