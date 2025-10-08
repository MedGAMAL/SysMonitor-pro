#!/usr/bin/env bash

# Check critical services status
check_critical_services() {
  local failed=()
  
  for service in "${CRITICAL_SERVICES[@]}"; do
    if systemctl is-active --quiet "$service" 2>/dev/null; then
      log_info "Service $service is running"
    else
      log_error "Service $service is NOT running"
      failed+=("$service")
    fi
  done
  
  if (( ${#failed[@]} > 0 )); then
    log_critical "Failed services: ${failed[*]}"
    return 1
  else
    log_info "All critical services are running"
    return 0
  fi
}