# PROJECT: Automated Backup and Cloud Sync System
A comprehensive bash script for automated project backups with cloud synchronization and email notifications.

# GROUP ONE
## Group Members
1. Winfred Asante - 052441360056
2. Cedric Boateng - 052441360005
3. David Addo - 052441360039
4. Lawrencia Abena-Owusuaa - 052441360085
5. Ebenezer Adomako Fosu - 052441360030
6. Ayuba Abdul-Basit Babinah - 052441360012
7. Josephine Osieku Djabakie Yeboah - 052441360012
8. Godson Logah - - 052441360080
9. Daniel Obeng - 052441360054

## Overview

This script performs the following operations:
- Creates compressed tar.gz backups of your project directory
- Syncs backups to a remote cloud server using rsync
- Maintains a configurable retention policy for old backups
- Sends email notifications on failure
- Provides detailed logging of all operations

## Prerequisites

### Required Software
```bash
# Install required packages on Ubuntu/Debian
sudo apt update
sudo apt install rsync mailutils tar
```

### SSH Key Setup
The script requires passwordless SSH access to your cloud server:

```bash
# Generate SSH key if you don't have one
ssh-keygen -t rsa -b 4096

# Copy your public key to the cloud server
ssh-copy-id your-username@your-droplet-ip

# Test the connection
ssh your-username@your-droplet-ip "exit"
```

## Configuration

### 1. Script Configuration

Edit the configuration variables at the top of `backup_sync.sh`:

```bash
# Update these variables with your specific details
CLOUD_USER="your-username"          # Your username on the cloud server
CLOUD_HOST="your-droplet-ip"        # IP address or hostname of your cloud server
CLOUD_PATH="/home/$CLOUD_USER/backups"  # Path where backups will be stored on cloud server 
RETENTION_DAYS=7                    # Number of days to keep old backups
```

### 2. Mailutils Configuration for Local Mail

#### Simple Local Mail

```bash
# Install mailutils
sudo apt install mailutils

# Configure postfix for local delivery only
sudo dpkg-reconfigure postfix
```

During configuration:
- Select "Local only"
- System mail name: Use your hostname or localhost
- Accept defaults for other options


#### Test Email Configuration

```bash
# Test local mail
echo "Test message" | mail -s "Test Subject" $(whoami)

# Check mail
mail
```

## Installation

### 1. Download and Setup

```bash
# Create project directory and initial directory structure if it does not exist
mkdir -p ~/myproject
mkdir -p ~/myproject/{backups,logs,scripts}

# Copy the script to your project directory
cp backup_sync.sh ~/myproject/scripts/

# Make the script executable
chmod +x ~/myproject/scripts/backup_sync.sh
```

### 2. Test the Script

```bash
# Run a test backup
cd ~/myproject/scripts
./backup_sync.sh
```

Check the log file for any issues:
```bash
cat ~/myproject/logs/backup.log
```

## Cron Configuration

### 1. Edit Crontab

```bash
crontab -e
```

### 2. Add Cron Jobs

#### Daily Backup at 2:00 AM
```bash
0 2 * * * /home/$(whoami)/myproject/scripts/backup_sync.sh
```

## Directory Structure

After setup, your project structure will look like:

```
~/myproject/
├── scripts/
|    └──backup_sync.sh         # Main backup script
├── backups/                   # Local backup storage
│   └── backup_20231201_020001.tar.gz
└── logs/                      # Log files
    └── backup.log
```

## Features

### Backup Creation
- Creates compressed tar.gz archives
- Excludes backup and log directories from the archive
- Uses timestamp-based naming convention
- Includes all project files and subdirectories

### Cloud Synchronization
- Uses rsync for efficient file transfer
- Tests SSH connectivity before attempting sync
- Creates remote directories automatically
- Handles connection failures gracefully

### Retention Management
- Automatically removes backups older than specified retention period
- Configurable retention policy (default: 7 days)
- Runs cleanup after each backup operation

### Error Handling
- Comprehensive error checking at each step
- Detailed logging of all operations
- Email notifications on backup failures
- Graceful handling of missing dependencies

### Logging
- Timestamped log entries

## Monitoring

### Check Recent Backups
```bash
ls -la ~/myproject/backups/
```

### View Logs
```bash
# View recent log entries
tail -f ~/myproject/logs/backup.log

# View specific date logs
grep "2023-12-01" ~/myproject/logs/backup.log
```

### Check Cron Job Status
```bash
# View cron logs
sudo journalctl -u cron

# Check if cron job ran
grep CRON /var/log/syslog | grep backup
```

## Troubleshooting

### Common Issues

#### SSH Connection Failed
- Verify SSH key setup: `ssh your-username@your-droplet-ip`
- Check network connectivity
- Ensure SSH service is running on remote server

#### Mail Command Not Found
```bash
sudo apt install mailutils
sudo dpkg-reconfigure postfix
```

#### Permission Denied
```bash
chmod +x backup_sync.sh
# Ensure user has write access to project directory
```

#### Backup Directory Not Created
- Check disk space: `df -h`
- Verify directory permissions
- Check log file for specific error messages

#### Cron Job Not Running
```bash
# Check cron service
sudo systemctl status cron

# Verify crontab entry
crontab -l

# Check cron logs
sudo tail -f /var/log/cron
```

### Log Analysis

Check for these common log messages:

- `"Backup Completed Successfully"` - All operations succeeded
- `"ERROR: Cannot connect to cloud server"` - SSH connectivity issue
- `"ERROR: Backup creation failed"` - Local backup problem
- `"WARNING: mail command not found"` - Email not configured

## Security Considerations

### File Permissions
```bash
# Secure the script
chmod 750 backup_sync.sh

# Secure log directory
chmod 750 logs/

# Secure backup directory
chmod 750 backups/
```

### SSH Security
- Use SSH keys instead of passwords
- Consider restricting SSH access to specific IPs
- Use a dedicated backup user on the cloud server

### Email Security
- Using local mail is a great choice for sensitive environments
- Monitor email notifications for suspicious activity


## Restoring from Cloud Server

### Prerequisites
- SSH access to your cloud server
- Same SSH key setup used for backups

### 1. Verify Cloud Connection

Before restoring, test your connection:

```bash
# Test SSH connection
ssh your-username@your-droplet-ip "echo 'Connection successful'"

# Test backup directory access
ssh your-username@your-droplet-ip "ls /home/your-username/backups/ | wc -l"
```

### 2. List Available Cloud Backups

```bash
# View all backups on cloud server
ssh your-username@your-droplet-ip "ls -la /home/your-username/backups/"

# View backups with file sizes
ssh your-username@your-droplet-ip "ls -lah /home/your-username/backups/"
```

### 3. Restore Single Backup File

#### Download Specific Backup
```bash
# Download one backup file to local machine
scp your-username@your-droplet-ip:/home/your-username/backups/filename ~/Downloads/     #replace the 'filename' with actual filename

# Extract the downloaded backup
cd ~
tar -xzf ~/Downloads/backup_20250803_020001.tar.gz

# Clean up downloaded file
rm ~/Downloads/backup_20250803_020001.tar.gz
```

### 3. Restore Complete Backup Folder

#### Download All Backups
```bash
# Create local directory for cloud backups
mkdir -p ~/cloud_backups

# Download entire backup folder from cloud
rsync -avz your-username@your-droplet-ip:/home/your-username/backups/ ~/cloud_backups/

# Verify downloads
ls -la ~/cloud_backups/
```

### 4. Troubleshooting Cloud Restore

#### Connection Issues
```bash
# Test SSH key authentication
ssh -v your-username@your-droplet-ip

# Check if backup directory exists
ssh your-username@your-droplet-ip "test -d /home/your-username/backups && echo 'Directory exists' || echo 'Directory missing'"
```

#### Permission Issues
```bash
# Check file permissions on cloud
ssh your-username@your-droplet-ip "ls -la /home/your-username/backups/"

# Fix permissions if needed
ssh your-username@your-droplet-ip "chmod 644 /home/your-username/backups/*.tar.gz"
```

#### Large File Downloads
```bash
# For large backups, use rsync with progress
rsync -avz --progress your-username@your-droplet-ip:/home/your-username/backups/backup_large.tar.gz ~/

# Resume interrupted downloads
rsync -avz --partial your-username@your-droplet-ip:/home/your-username/backups/backup_large.tar.gz ~/
```