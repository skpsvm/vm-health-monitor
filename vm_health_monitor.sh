#!/bin/bash

################################################################################
# VM Health Monitor Script
# This script analyzes the health of a virtual machine based on:
# - CPU utilization
# - Memory utilization
# - Disk space utilization
#
# Health Status:
# - Healthy: All parameters are LESS than 60% utilized
# - Unhealthy: ANY parameter is 60% or MORE utilized
#
# Usage:
#   ./vm_health_monitor.sh         # Normal mode
#   ./vm_health_monitor.sh explain # Explain mode with detailed analysis
################################################################################

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Threshold percentage
THRESHOLD=60

# Check if explain mode is enabled
EXPLAIN_MODE=false
if [ "$1" = "explain" ]; then
    EXPLAIN_MODE=true
fi

echo "========================================"
echo "   VM Health Monitoring System"
echo "========================================"
echo ""

# Function to get CPU utilization
get_cpu_usage() {
    # Using top command to get CPU usage (averaged over 1 second)
    # We get the idle percentage and subtract from 100 to get usage
    local cpu_idle=$(top -bn2 -d 1 | grep "Cpu(s)" | tail -n1 | awk '{print $8}' | cut -d'%' -f1)
    local cpu_usage=$(echo "100 - $cpu_idle" | bc)
    # Round to integer
    cpu_usage=$(printf "%.0f" "$cpu_usage")
    echo "$cpu_usage"
}

# Function to get Memory utilization
get_memory_usage() {
    # Using free command to get memory usage percentage
    local mem_usage=$(free | grep Mem | awk '{printf "%.0f", ($3/$2) * 100}')
    echo "$mem_usage"
}

# Function to get Disk space utilization
get_disk_usage() {
    # Using df command to get disk usage for root partition
    local disk_usage=$(df -h / | tail -n1 | awk '{print $5}' | cut -d'%' -f1)
    echo "$disk_usage"
}

# Explanation functions
explain_cpu() {
    local usage=$1
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}CPU USAGE EXPLANATION (${usage}%)${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ "$usage" -ge "$THRESHOLD" ]; then
        echo -e "${RED}⚠ HIGH CPU USAGE DETECTED${NC}"
        echo ""
        echo "Possible causes:"
        echo "  • Resource-intensive processes running"
        echo "  • High number of concurrent users/requests"
        echo "  • Inefficient application code or queries"
        echo "  • Malware or crypto-mining processes"
        echo ""
        echo "Recommended actions:"
        echo "  1. Check top CPU-consuming processes:"
        echo "     $ top -bn1 | head -20"
        echo "     $ ps aux --sort=-%cpu | head -10"
        echo ""
        echo "  2. Monitor CPU usage over time:"
        echo "     $ mpstat 1 5"
        echo ""
        echo "  3. Check for zombie processes:"
        echo "     $ ps aux | grep defunct"
        echo ""
        echo "  4. Consider vertical scaling (add more CPU cores)"
    else
        echo -e "${GREEN}✓ CPU usage is within healthy limits${NC}"
        echo ""
        echo "Current CPU utilization of ${usage}% is below the ${THRESHOLD}% threshold."
        echo "The system has sufficient CPU resources available."
    fi
}

explain_memory() {
    local usage=$1
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}MEMORY USAGE EXPLANATION (${usage}%)${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ "$usage" -ge "$THRESHOLD" ]; then
        echo -e "${RED}⚠ HIGH MEMORY USAGE DETECTED${NC}"
        echo ""
        echo "Possible causes:"
        echo "  • Memory leaks in applications"
        echo "  • Insufficient RAM for workload"
        echo "  • Too many services running simultaneously"
        echo "  • Large cache or buffer usage"
        echo ""
        echo "Recommended actions:"
        echo "  1. Check memory usage details:"
        echo "     $ free -h"
        echo "     $ cat /proc/meminfo"
        echo ""
        echo "  2. Identify memory-hungry processes:"
        echo "     $ ps aux --sort=-%mem | head -10"
        echo ""
        echo "  3. Check for memory leaks:"
        echo "     $ vmstat 1 5"
        echo ""
        echo "  4. Clear cache if safe to do so:"
        echo "     $ sudo sync && sudo sysctl -w vm.drop_caches=3"
        echo ""
        echo "  5. Consider adding more RAM or enabling swap"
    else
        echo -e "${GREEN}✓ Memory usage is within healthy limits${NC}"
        echo ""
        echo "Current memory utilization of ${usage}% is below the ${THRESHOLD}% threshold."
        echo "The system has sufficient memory resources available."
    fi
}

explain_disk() {
    local usage=$1
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}DISK USAGE EXPLANATION (${usage}%)${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ "$usage" -ge "$THRESHOLD" ]; then
        echo -e "${RED}⚠ HIGH DISK USAGE DETECTED${NC}"
        echo ""
        echo "Possible causes:"
        echo "  • Large log files accumulating"
        echo "  • Temporary files not being cleaned"
        echo "  • Database or application data growth"
        echo "  • Old backup files"
        echo ""
        echo "Recommended actions:"
        echo "  1. Check disk usage breakdown:"
        echo "     $ df -h"
        echo "     $ du -sh /* 2>/dev/null | sort -hr | head -10"
        echo ""
        echo "  2. Find large files:"
        echo "     $ find / -type f -size +100M 2>/dev/null | xargs ls -lh"
        echo ""
        echo "  3. Clean up system logs:"
        echo "     $ sudo journalctl --vacuum-time=7d"
        echo "     $ sudo find /var/log -type f -name '*.gz' -delete"
        echo ""
        echo "  4. Remove old packages and cache:"
        echo "     $ sudo apt-get autoremove -y"
        echo "     $ sudo apt-get clean"
        echo ""
        echo "  5. Check for large Docker images (if applicable):"
        echo "     $ docker system df"
        echo "     $ docker system prune -a"
        echo ""
        echo "  6. Consider expanding disk space"
    else
        echo -e "${GREEN}✓ Disk usage is within healthy limits${NC}"
        echo ""
        echo "Current disk utilization of ${usage}% is below the ${THRESHOLD}% threshold."
        echo "The system has sufficient disk space available."
    fi
}


# Get current utilization values
echo "Collecting system metrics..."
echo ""

CPU_USAGE=$(get_cpu_usage)
MEMORY_USAGE=$(get_memory_usage)
DISK_USAGE=$(get_disk_usage)

# Display current metrics
echo "Current System Utilization:"
echo "----------------------------"
echo -e "CPU Usage:    ${YELLOW}${CPU_USAGE}%${NC}"
echo -e "Memory Usage: ${YELLOW}${MEMORY_USAGE}%${NC}"
echo -e "Disk Usage:   ${YELLOW}${DISK_USAGE}%${NC}"
echo ""

# Determine health status
UNHEALTHY=false

echo "Health Analysis (Threshold: ${THRESHOLD}%):"
echo "----------------------------"

# Check CPU
if [ "$CPU_USAGE" -ge "$THRESHOLD" ]; then
    echo -e "CPU:    ${RED}✗ UNHEALTHY${NC} (${CPU_USAGE}% >= ${THRESHOLD}%)"
    UNHEALTHY=true
else
    echo -e "CPU:    ${GREEN}✓ HEALTHY${NC} (${CPU_USAGE}% < ${THRESHOLD}%)"
fi

if [ "$EXPLAIN_MODE" = true ]; then
    explain_cpu "$CPU_USAGE"
fi

# Check Memory
if [ "$MEMORY_USAGE" -ge "$THRESHOLD" ]; then
    echo -e "Memory: ${RED}✗ UNHEALTHY${NC} (${MEMORY_USAGE}% >= ${THRESHOLD}%)"
    UNHEALTHY=true
else
    echo -e "Memory: ${GREEN}✓ HEALTHY${NC} (${MEMORY_USAGE}% < ${THRESHOLD}%)"
fi

if [ "$EXPLAIN_MODE" = true ]; then
    explain_memory "$MEMORY_USAGE"
fi

# Check Disk
if [ "$DISK_USAGE" -ge "$THRESHOLD" ]; then
    echo -e "Disk:   ${RED}✗ UNHEALTHY${NC} (${DISK_USAGE}% >= ${THRESHOLD}%)"
    UNHEALTHY=true
else
    echo -e "Disk:   ${GREEN}✓ HEALTHY${NC} (${DISK_USAGE}% < ${THRESHOLD}%)"
fi

if [ "$EXPLAIN_MODE" = true ]; then
    explain_disk "$DISK_USAGE"
fi

echo ""
echo "========================================"

# Final verdict
if [ "$UNHEALTHY" = true ]; then
    echo -e "VM Health Status: ${RED}UNHEALTHY${NC}"
    echo "========================================"
    
    if [ "$EXPLAIN_MODE" = true ]; then
        echo ""
        echo -e "${YELLOW}ℹ Summary:${NC}"
        echo "One or more system resources are above the ${THRESHOLD}% threshold."
        echo "Review the detailed explanations above for specific recommendations."
        echo ""
    fi
    
    exit 1
else
    echo -e "VM Health Status: ${GREEN}HEALTHY${NC}"
    echo "========================================"
    
    if [ "$EXPLAIN_MODE" = true ]; then
        echo ""
        echo -e "${GREEN}ℹ Summary:${NC}"
        echo "All system resources are operating within healthy limits."
        echo "No action required at this time."
        echo ""
    fi
    
    exit 0
fi

