#!/bin/bash

# ====== CONFIGURATION ======
CONTAINER_NAME="PostgresCont"
DB_USER="rishav"
DB_NAME="testdb"
BACKUP_DIR="/home/user/testing/postgres_backups"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
S3_BUCKET="s3://rishav-demo-postgres-backup"

# Create backup directory if not exists
mkdir -p $BACKUP_DIR

# Backup only data (no schema)
BACKUP_FILE=${DB_NAME}_data_$DATE.sql
docker exec $CONTAINER_NAME \
  pg_dump -U $DB_USER --data-only --inserts $DB_NAME \
  > $BACKUP_DIR/$BACKUP_FILE

# Compress backup
gzip $BACKUP_DIR/$BACKUP_FILE

# Upload to AWS S3
aws s3 cp $BACKUP_DIR/$BACKUP_FILE.gz $S3_BUCKET/

# Delete local backups older than 7 days
find $BACKUP_DIR -type f -name "*.sql.gz" -mtime +7 -exec rm {} \;

echo "[$(date)] Backup complete: $BACKUP_FILE.gz uploaded to $S3_BUCKET"

