#!/usr/bin/env bash

# List top CPU consuming processes
list_top_processes() {
  log_info "Top 10 processes by CPU usage:"
  ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -11
  
  # Check for high CPU processes
  local high_cpu_procs=$(ps -eo pid,user,%cpu,comm --no-headers --sort=-%cpu | awk '$3 > 80')
  if [[ -n "$high_cpu_procs" ]]; then
    log_warning "High CPU processes detected (>80%):"
    echo "$high_cpu_procs"
  fi
}

# Check for zombie processes
find_zombie_processes() {
  local zombies=$(ps -eo pid,stat,comm | awk '$2 ~ /Z/')
  if [[ -n "$zombies" ]]; then
    log_warning "Zombie processes found:"
    echo "$zombies"
    return 1
  else
    log_info "No zombie processes found"
    return 0
  fi
}
