# VM Health Monitor Script

A comprehensive shell script that monitors the health of Ubuntu virtual machines based on CPU, memory, and disk space utilization.

## 🎯 Health Criteria

- **HEALTHY**: All resources are **below 60%** utilization
- **UNHEALTHY**: Any resource is **60% or above** utilization

## 📋 Features

✅ Monitors three critical system metrics:
- **CPU Usage** - Real-time CPU utilization
- **Memory Usage** - RAM consumption
- **Disk Usage** - Root partition space utilization

✅ Two modes of operation:
- **Normal Mode** - Quick health check with status summary
- **Explain Mode** - Detailed analysis with troubleshooting recommendations

✅ Color-coded output for easy visualization

✅ Exit codes for automation (0 = healthy, 1 = unhealthy)

## 🚀 Usage

### Normal Mode
```bash
./vm_health_monitor.sh
```

This provides a quick overview of system health:
- Current utilization percentages
- Health status for each metric
- Overall VM health verdict

### Explain Mode
```bash
./vm_health_monitor.sh explain
```

This provides detailed explanations including:
- Possible causes for high utilization
- Specific Ubuntu commands to investigate issues
- Step-by-step troubleshooting recommendations
- Actionable remediation steps

## 📊 Example Output

### Normal Mode Output
```
========================================
   VM Health Monitoring System
========================================

Collecting system metrics...

Current System Utilization:
----------------------------
CPU Usage:    48%
Memory Usage: 71%
Disk Usage:   4%

Health Analysis (Threshold: 60%):
----------------------------
CPU:    ✓ HEALTHY (48% < 60%)
Memory: ✗ UNHEALTHY (71% >= 60%)
Disk:   ✓ HEALTHY (4% < 60%)

========================================
VM Health Status: UNHEALTHY
========================================
```

### Explain Mode Output
When you run with `explain`, you'll get detailed explanations for each metric including:
- Root cause analysis
- Diagnostic commands for Ubuntu systems
- Specific remediation steps
- Performance optimization tips

## 🛠️ System Requirements

- **OS**: Ubuntu (or Debian-based Linux)
- **Required Commands**: 
  - `top` - CPU monitoring
  - `free` - Memory monitoring
  - `df` - Disk space monitoring
  - `bc` - Calculations

## 🔧 Installation

1. Make the script executable:
```bash
chmod +x vm_health_monitor.sh
```

2. Run the script:
```bash
./vm_health_monitor.sh
```

## 🤖 Automation

You can use this script in automation workflows:

```bash
# Check if VM is healthy (exit code 0 = healthy, 1 = unhealthy)
if ./vm_health_monitor.sh; then
    echo "VM is healthy, proceeding..."
else
    echo "VM is unhealthy, triggering alerts..."
    # Add your alerting logic here
fi
```

## 📧 Integration with Monitoring

You can integrate this with cron jobs for scheduled monitoring:

```bash
# Run health check every hour
0 * * * * /path/to/vm_health_monitor.sh >> /var/log/vm_health.log 2>&1

# Run with explanations when unhealthy (for detailed logs)
0 * * * * /path/to/vm_health_monitor.sh explain >> /var/log/vm_health_detailed.log 2>&1
```

## 🎨 Color Legend

- 🟢 **Green** - Healthy status
- 🔴 **Red** - Unhealthy status
- 🟡 **Yellow** - Metric values
- 🔵 **Blue** - Explanation headers

## 📝 Customization

You can modify the threshold by changing the `THRESHOLD` variable in the script:

```bash
THRESHOLD=60  # Change this to your preferred threshold (e.g., 70, 80)
```

## 🐛 Troubleshooting

If the script doesn't run:
1. Ensure it has execute permissions: `chmod +x vm_health_monitor.sh`
2. Check that required commands are installed: `which top free df bc`
3. Run with bash explicitly: `bash vm_health_monitor.sh`

## 📄 License

Free to use and modify for your monitoring needs.
