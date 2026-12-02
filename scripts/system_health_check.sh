
#!/bin/bash

# Monitoring thresholds
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=200

# Log file
LOG_FILE="system_health.log"

# Current timestamp
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

echo "======================================"
echo "       SYSTEM HEALTH REPORT"
echo "======================================"
echo "Time: $TIMESTAMP"

# 1. Check CPU usage
read_cpu_stats() {
    awk '/^cpu / {
        idle = $5 + $6
        total = 0
        for (i = 2; i <= NF; i++) total += $i
        print total, idle
        exit
    }' /proc/stat
}

read -r TOTAL1 IDLE1 < <(read_cpu_stats)
sleep 1
read -r TOTAL2 IDLE2 < <(read_cpu_stats)

CPU_USAGE=$(awk -v t1="$TOTAL1" -v t2="$TOTAL2" \
    -v i1="$IDLE1" -v i2="$IDLE2" \
    'BEGIN {
        total = t2 - t1
        idle = i2 - i1
        if (total > 0)
            printf "%.1f", (1 - idle / total) * 100
        else
            print 0
    }')

echo "CPU Usage: $CPU_USAGE%"

# 2. Check memory usage
MEMORY_USAGE=$(free | awk '/Mem:/ {
    printf "%.1f", (($2 - $7) / $2) * 100
}')

echo "Memory Usage: $MEMORY_USAGE%"

# 3. Check disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {
    gsub("%", "", $5)
    print $5
}')

echo "Disk Usage: $DISK_USAGE%"

# 4. Count running processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "Running Processes: $PROCESS_COUNT"

echo "--------------------------------------"

# Check thresholds and generate alerts
STATUS="HEALTHY"

if awk -v usage="$CPU_USAGE" -v limit="$CPU_THRESHOLD" \
    'BEGIN {exit !(usage > limit)}'; then
    echo "ALERT: CPU usage is above $CPU_THRESHOLD%"
    STATUS="WARNING"
fi

if awk -v usage="$MEMORY_USAGE" -v limit="$MEMORY_THRESHOLD" \
    'BEGIN {exit !(usage > limit)}'; then
    echo "ALERT: Memory usage is above $MEMORY_THRESHOLD%"
    STATUS="WARNING"
fi

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    echo "ALERT: Disk usage is above $DISK_THRESHOLD%"
    STATUS="WARNING"
fi

if [ "$PROCESS_COUNT" -gt "$PROCESS_THRESHOLD" ]; then
    echo "ALERT: Running processes exceed $PROCESS_THRESHOLD"
    STATUS="WARNING"
fi

if [ "$STATUS" = "HEALTHY" ]; then
    echo "System status: HEALTHY"
else
    echo "System status: WARNING"
fi

echo "--------------------------------------"

# Display top 5 CPU-consuming processes
echo "Top 5 CPU-consuming processes:"
ps -eo pid,comm,%cpu --sort=-%cpu | head -n 6

# Save report to log file
{
    echo "[$TIMESTAMP] CPU: $CPU_USAGE% | Memory: $MEMORY_USAGE% | Disk: $DISK_USAGE% | Processes: $PROCESS_COUNT | Status: $STATUS"
} >> "$LOG_FILE"

echo "Report saved to $LOG_FILE"
