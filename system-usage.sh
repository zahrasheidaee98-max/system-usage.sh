
#!/bin/bash

# SERVER MONITORING PROJECT - SETUP

#server-monitor/
#│
#├── server_report.sh
#│
#├── logs/
#│   ├── server_report.log
#│   └── error.log
#│
#└── backup/
#    ├── server_report.sh
#    └── second_copy/


BASE_DIR="$HOME/server-monitor"
REPORT_FILE="$BASE_DIR/server_report.sh"
LOG_DIR="$BASE_DIR/logs"
BACKUP_DIR="$BASE_DIR/backup"
SECOND_BACKUP="$BACKUP_DIR/second_copy"

# Create project directories
mkdir -p "$LOG_DIR" "$BACKUP_DIR" "$SECOND_BACKUP"

echo "       SERVER MONITORING SETUP             "
echo "=========================================="

# 1. Check if server_report.sh exists

if [ -f "$REPORT_FILE" ]; then

    echo "server_report.sh already exists."

    echo "Creating backup of previous version..."

    BACKUP_NAME="server_report_$(date +%Y%m%d_%H%M%S).tar.gz"

    tar -czf "$BACKUP_DIR/$BACKUP_NAME" -C "$BASE_DIR" server_report.sh

    if [ $? -ne 0 ]; then
        echo "ERROR: Backup creation failed!"
        exit 1
    fi

    echo "First backup created successfully."

    # Create second backup copy using rsync

    if command -v rsync >/dev/null 2>&1; then

        if rsync -av "$BACKUP_DIR/$BACKUP_NAME" "$SECOND_BACKUP/"; then
            echo "Second backup created successfully."
        else
            echo "ERROR: Second backup failed!"
            exit 1
        fi

    else

        echo "ERROR: rsync is not installed."
        exit 1

    fi

    echo "Updating existing server_report.sh..."

else

    echo "server_report.sh does not exist."
    echo "Creating new file..."

fi

# 2. Write monitoring script

cat > "$REPORT_FILE" <<'REPORT_EOF'


# SERVER RESOURCE MONITORING


BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LOG_DIR="$BASE_DIR/logs"
LOG_FILE="$LOG_DIR/server_report.log"

mkdir -p "$LOG_DIR"

# Logging function

log() {
    echo "$1" | tee -a "$LOG_FILE"
}

# Graceful shutdown

shutdown_handler() {

    log ""
    log "=========================================="
    log "SIGTERM received!"
    log "Monitoring script is stopping safely."
    log "Shutdown time: $(date)"
    log "=========================================="

    exit 0
}

trap shutdown_handler SIGTERM
trap shutdown_handler SIGINT

# Start report

log ""
log "=========================================="
log "       SERVER RESOURCE REPORT             "
log "=========================================="

log "Date: $(date)"
log "Hostname: $(hostname)"
log "Uptime: $(uptime -p)"


# 1. MEMORY USAGE

log ""
log "--------------- MEMORY -------------------"

free -h | awk '
/^Mem:/ {
    print "Total Memory:     " $2
    print "Used Memory:      " $3
    print "Free Memory:      " $4
    print "Available Memory: " $7
}' | tee -a "$LOG_FILE"

# 2. CPU USAGE

log ""
log "---------------- CPU ---------------------"

read_cpu() {

    read -r _ user nice system idle iowait irq softirq steal rest < /proc/stat

    CPU_IDLE=$((idle + iowait))

    CPU_TOTAL=$((user + nice + system + idle + iowait + irq + softirq + steal))
}

read_cpu

OLD_IDLE=$CPU_IDLE
OLD_TOTAL=$CPU_TOTAL

sleep 1

read_cpu

IDLE_DIFF=$((CPU_IDLE - OLD_IDLE))
TOTAL_DIFF=$((CPU_TOTAL - OLD_TOTAL))

if (( TOTAL_DIFF > 0 )); then

    CPU_USAGE=$(awk -v idle="$IDLE_DIFF" -v total="$TOTAL_DIFF" \
        'BEGIN {printf "%.2f", (total-idle)*100/total}')

else

    CPU_USAGE="N/A"

fi

log "CPU Usage: ${CPU_USAGE}%"

# 3. DISK USAGE

log ""
log "---------------- DISK --------------------"

df -hP / | awk '
NR==2 {
    print "Filesystem: " $1
    print "Total Disk: " $2
    print "Used Disk:  " $3
    print "Free Disk:  " $4
    print "Usage:      " $5
}' | tee -a "$LOG_FILE"

# 4. SWAP USAGE

log ""
log "---------------- SWAP --------------------"

free -h | awk '
/^Swap:/ {
    print "Total Swap: " $2
    print "Used Swap:  " $3
    print "Free Swap:  " $4
}' | tee -a "$LOG_FILE"

# 5. PROCESS MONITORING

log ""
log "------------- PROCESS STATUS -------------"

log "Top 10 processes by CPU usage:"

ps -eo pid,comm,stat,cls,ni,pcpu,pmem \
    --sort=-pcpu | head -n 11 | tee -a "$LOG_FILE"

#log ""
#log "Process state guide:"
#log "R = Running or Runnable"
#log "S = Sleeping"
#log "D = Uninterruptible Sleep"
#log "T = Stopped"
#log "Z = Zombie"

#log ""
#log "Scheduling class:"
#log "TS = Time Sharing"
#log "FF = Real-time FIFO"
#log "RR = Real-time Round Robin"

# 6. REPORT COMPLETED

log ""
log "=========================================="
log "          REPORT COMPLETED                "
log "=========================================="

exit 0

REPORT_EOF

# 3. Make script executable

chmod +x "$REPORT_FILE"

echo "Monitoring script created/updated."

# 4. Check required commands

for cmd in tar rsync crontab free ps df awk; do

    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: $cmd is not installed."
        exit 1
    fi

done

# 5. Configure Cron

CRON_TAG="# SERVER_MONITOR_REPORT"

CRON_JOB="0 8 * * * /bin/bash $REPORT_FILE $CRON_TAG"

REBOOT_JOB="@reboot /bin/bash $REPORT_FILE $CRON_TAG"

# Preserve other cron jobs and replace our own entries

(
    crontab -l 2>/dev/null | grep -vF "$CRON_TAG"

    echo "$CRON_JOB"
    echo "$REBOOT_JOB"

) | crontab -

echo "Cron jobs configured successfully."

# 6. Show installed Cron jobs

echo ""
echo "Current Cron configuration:"

crontab -l

# 7. Run first report

echo ""
echo "Running first server report..."

/bin/bash "$REPORT_FILE"

# 8. Setup completed

echo ""
echo "=========================================="
echo "       SETUP COMPLETED SUCCESSFULLY       "
echo "=========================================="

echo "Project directory: $BASE_DIR"
echo "Report script: $REPORT_FILE"
echo "Log file: $LOG_DIR/server_report.log"
echo "Backup directory: $BACKUP_DIR"

echo "Daily report time: 08:00 AM"
echo "Startup report: Enabled"
