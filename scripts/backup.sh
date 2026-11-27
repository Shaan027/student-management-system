#!/bin/bash
set -euo pipefail

BUCKET_NAME="${1:-${S3_BACKUP_BUCKET:-}}"
if [ -z "$BUCKET_NAME" ]; then
  echo "ERROR: S3 bucket name required. Usage: ./backup.sh <s3-bucket-name>"
  exit 1
fi

APP_DIR="$HOME/student-management-system"
DATA_DIR="$APP_DIR/app/data"

if [ ! -d "$DATA_DIR" ]; then
  echo "ERROR: Data directory $DATA_DIR does not exist."
  exit 1
fi

TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
ARCHIVE_NAME="student-data-backup-${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="/tmp/${ARCHIVE_NAME}"

echo "Creating archive $ARCHIVE_NAME..."
tar -czf "$ARCHIVE_PATH" -C "$APP_DIR/app" data

echo "Uploading $ARCHIVE_NAME to s3://${BUCKET_NAME}/backups/ ..."
if aws s3 cp "$ARCHIVE_PATH" "s3://${BUCKET_NAME}/backups/${ARCHIVE_NAME}"; then
  rm -f "$ARCHIVE_PATH"
  echo "SUCCESS: Backup uploaded to s3://${BUCKET_NAME}/backups/${ARCHIVE_NAME}"
else
  rm -f "$ARCHIVE_PATH"
  echo "ERROR: Failed to upload backup to S3."
  exit 1
fi
