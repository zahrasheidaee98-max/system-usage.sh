# system-usage.sh
A Bash script to monitor Linux system resources, including CPU, memory, disk, swap usage, and running processes.
# System Usage Monitor

A Bash-based Linux system monitoring script designed to collect and report essential system resource information.

## Project Overview

This project monitors important Linux system resources and generates a report containing system performance information.

It is a hands-on learning project created to practice Linux administration and Bash scripting.

## Features

- **CPU Monitoring:** Calculates CPU usage percentage.
- **Memory Monitoring:** Displays total, used, and available RAM.
- **Disk Monitoring:** Checks disk space usage.
- **Swap Monitoring:** Displays swap memory information.
- **Process Monitoring:** Lists running processes and their resource usage.
- **Logging:** Displays monitoring information in the terminal and saves it to a log file.
- **Automatic Execution:** Supports scheduling with Cron.
- **Backup:** Creates compressed backups and additional copies of report files.
- **Signal Handling:** Uses `trap` to handle termination signals.

## Technologies Used

- Linux
- Bash Scripting
- Cron
- `free`
- `df`
- `ps`
- `awk`
- `tar`
- `rsync`

## Project Structure

```text
server-monitor/
├── server_report.sh
├── logs/
│   ├── server_report.log
│   └── error.log
└── backup/
    ├── server_report_YYYYMMDD_HHMMSS.tar.gz
    └── second_copy/