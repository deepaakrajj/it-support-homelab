#!/usr/bin/env bash
# lab-maintenance.sh - DB backup, service health check, resource logging
set -uo pipefail

BACKUP_DIR="/var/backups/labdb"
LOG="/var/log/lab-maintenance.log"
DB="labdb"
KEEP=7
CNF="/etc/labapp/backup.cnf"
DISK_WARN=85
TS="$(date +%Y%m%d-%H%M%S)"

log() { echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }

[[ $EUID -eq 0 ]] || { echo "Run as root"; exit 1; }
mkdir -p "$BACKUP_DIR" && chmod 700 "$BACKUP_DIR"
log "===== maintenance start ====="

# 1. Service health: restart if down
for svc in apache2 mysql; do
    if systemctl is-active --quiet "$svc"; then
        log "OK: $svc running"
    else
        log "WARN: $svc down - restarting"
        if systemctl restart "$svc" && systemctl is-active --quiet "$svc"; then
            log "OK: $svc restarted"
        else
            log "ERROR: $svc failed to restart"
        fi
    fi
done

# 2. Backup: timestamped + gzip + integrity check
FILE="$BACKUP_DIR/${DB}-${TS}.sql.gz"
if mysqldump --defaults-extra-file="$CNF" --single-transaction --no-tablespaces \
      --routines --triggers "$DB" | gzip > "$FILE" && gzip -t "$FILE"; then
    chmod 600 "$FILE"
    log "OK: backup $FILE ($(du -h "$FILE" | cut -f1))"
else
    log "ERROR: backup failed"
    rm -f "$FILE"
fi

# 2b. Offsite copy to S3 (least-privilege IAM user: upload-only)
S3_BUCKET="labdb-backups-ACCOUNT_ID"
if [[ -f "$FILE" ]] && AWS_SHARED_CREDENTIALS_FILE=/etc/labapp/aws-backup.credentials \
     aws s3 cp "$FILE" "s3://$S3_BUCKET/backups/$(basename "$FILE")" --region us-east-2 --only-show-errors; then
    log "OK: uploaded to s3://$S3_BUCKET/backups/"
else
    log "ERROR: S3 upload failed"
fi

# 3. Retention: keep newest $KEEP
ls -1t "$BACKUP_DIR"/${DB}-*.sql.gz 2>/dev/null | tail -n +$((KEEP + 1)) | while read -r old; do
    rm -f "$old" && log "Removed old backup: $old"
done

# 4. Disk + memory usage
DISK_PCT=$(df --output=pcent / | tail -1 | tr -dc '0-9')
log "Disk /: $(df -h --output=used,size,pcent / | tail -1 | xargs)"
(( DISK_PCT >= DISK_WARN )) && log "WARN: disk usage ${DISK_PCT}% >= ${DISK_WARN}%"
log "Memory: $(free -m | awk '/^Mem:/ {printf "used %dMB / total %dMB (%.0f%%)", $3, $2, $3/$2*100}')"

log "===== maintenance end ====="
