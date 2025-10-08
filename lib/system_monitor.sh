#!/usr/bin/env bash

# CPU monitoring using simple top command
monitor_cpu_usage() {
  local usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | sed 's/%us,//' | cut -d'%' -f1)
  usage=${usage%.*}  # Remove decimal part
  
  local status=0
  if (( usage >= CPU_CRIT )); then
    log_critical "CPU CRITICAL: ${usage}% (threshold: ${CPU_CRIT}%)"
    status=2
  elif (( usage >= CPU_WARN )); then
    log_warning "CPU WARNING: ${usage}% (threshold: ${CPU_WARN}%)"
    status=1
  else
    log_info "CPU OK: ${usage}%"
  fi
  
  return $status
}

# Memory monitoring using free command
monitor_memory_usage() {
  local mem_info=$(free | grep Mem)
  local total=$(echo $mem_info | awk '{print $2}')
  local used=$(echo $mem_info | awk '{print $3}')
  local mem_pct=$((used * 100 / total))
  
  local status=0
  if (( mem_pct >= MEM_CRIT )); then
    log_critical "MEMORY CRITICAL: ${mem_pct}% (threshold: ${MEM_CRIT}%)"
    status=2
  elif (( mem_pct >= MEM_WARN )); then
    log_warning "MEMORY WARNING: ${mem_pct}% (threshold: ${MEM_WARN}%)"
    status=1
  else
    log_info "Memory OK: ${mem_pct}%"
  fi
  
  return $status
}

# Disk space monitoring 
monitor_disk_space() {
  local disk_usage=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
  
  local status=0
  if (( disk_usage >= DISK_CRIT )); then
    log_critical "DISK CRITICAL: / is ${disk_usage}% full (threshold: ${DISK_CRIT}%)"
    status=2
  elif (( disk_usage >= DISK_WARN )); then
    log_warning "DISK WARNING: / is ${disk_usage}% full (threshold: ${DISK_WARN}%)"
    status=1
  else
    log_info "Disk OK: / is ${disk_usage}% full"
  fi
  
  return $status
}

# System load monitoring (simple version)
monitor_system_load() {
  local load1=$(uptime | awk -F'load average:' '{print $2}' | awk -F, '{print $1}' | xargs)
  log_info "System load: ${load1}"
  return 0
}
