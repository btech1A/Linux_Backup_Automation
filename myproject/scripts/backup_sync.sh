#!/bin/bash

# Automated Backup and Cloud Sync System
# Final Project - Group 1 (BTCT 1A)

# Configuration variables
PROJECT_DIR="$HOME/myproject"
BACKUP_DIR="$PROJECT_DIR/backups"
LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/backup.log"
DATE_STAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="backup_$DATE_STAMP.tar.gz"
BACKUP_PATH="$BACKUP_DIR/$BACKUP_NAME"
RETENTION_DAYS=7

# Cloud configuration - UPDATE THESE
CLOUD_USER="your-username"
CLOUD_HOST="your-droplet-ip"
CLOUD_PATH="/home/$CLOUD_USER/backups"

# Email configuration - UPDATE THIS
EMAIL_TO="$(whoami)"

# Function to log messages
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1"
}

# Function to setup directories
setup_directories() {
    mkdir -p "$BACKUP_DIR" "$LOG_DIR"
    if [ $? -eq 0 ]; then
        log_message "Directories created successfully"
        return 0
    else
        log_message "ERROR: Failed to create directories"
        return 1
    fi
}

# Function to create backup using tar
create_backup() {
    log_message "Starting backup creation..."

    if [ ! -d "$PROJECT_DIR" ]; then
        log_message "ERROR: Project directory does not exist"
        return 1
    fi

    # Create compressed backup using tar
    tar -czf "$BACKUP_PATH" -C "$HOME" \
        --exclude="myproject/backups" \
        --exclude="myproject/logs" \
        myproject

    if [ $? -eq 0 ]; then
        log_message "Backup created: $BACKUP_NAME"
        return 0
    else
        log_message "ERROR: Backup creation failed"
        return 1
    fi
}

# Function to sync to cloud using rsync
sync_to_cloud() {
    log_message "Starting cloud sync..."

    # Test connection
    ssh -o ConnectTimeout=10 -o BatchMode=yes "$CLOUD_USER@$CLOUD_HOST" "exit" 2>/dev/null
    if [ $? -ne 0 ]; then
        log_message "ERROR: Cannot connect to cloud server"
        return 1
    fi

    # Create backup directory on cloud
    ssh "$CLOUD_USER@$CLOUD_HOST" "mkdir -p $CLOUD_PATH" 2>/dev/null

    # Sync using rsync
    rsync -avz "$BACKUP_PATH" "$CLOUD_USER@$CLOUD_HOST:$CLOUD_PATH/"

    if [ $? -eq 0 ]; then
        log_message "Cloud sync completed successfully"
        return 0
    else
        log_message "ERROR: Cloud sync failed"
        return 1
    fi
}

# Function to send email alert
send_failure_email() {
    log_message "Sending failure notification..."

    if ! command -v mail >/dev/null 2>&1; then
        log_message "WARNING: mail command not found"
        return 1
    fi

    echo "Backup failed on $(hostname) at $(date). Check log: $LOG_FILE" | \
        mail -s "Backup Failure Alert" "$EMAIL_TO"

    if [ $? -eq 0 ]; then
        log_message "Email sent to $EMAIL_TO"
    else
        log_message "ERROR: Failed to send email"
    fi
}

# Function to cleanup old backups
cleanup_old_backups() {
    log_message "Cleaning up old backups..."
    find "$BACKUP_DIR" -name "backup_*.tar.gz" -mtime +"$RETENTION_DAYS" -delete
}

# Main execution
main() {
    log_message "=== Starting Backup Process ==="

    local success=true

    # Setup directories
    if ! setup_directories; then
        success=false
    fi

    # Create backup
    if [ "$success" = true ] && ! create_backup; then
        success=false
    fi

    # Sync to cloud
    if [ "$success" = true ] && ! sync_to_cloud; then
        success=false
    fi

    # Cleanup old backups
    cleanup_old_backups

    # Handle results
    if [ "$success" = true ]; then
        log_message "=== Backup Completed Successfully ==="
    else
        log_message "=== Backup Failed ==="
        send_failure_email
        exit 1
    fi
}

# Run main function
main "$@"