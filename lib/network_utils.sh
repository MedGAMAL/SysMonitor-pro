#!/usr/bin/env bash

# Simple network connectivity check
check_network_connectivity() {
  local host="8.8.8.8"
  
  if ping -c1 -W2 "$host" >/dev/null 2>&1; then
    log_info "Network connectivity OK (ping to $host successful)"
    return 0
  else
    log_error "Network connectivity FAILED (cannot ping $host)"
    return 1
  fi
}

# Show network interface status
monitor_network_interfaces() {
  log_info "Network interfaces:"
  ip addr show 2>/dev/null || ifconfig -a 2>/dev/null || log_error "Cannot get network interface info"
}

# Show listening ports
check_open_ports() {
  log_info "Listening ports:"
  ss -tlnp 2>/dev/null | head -10 || netstat -tlnp 2>/dev/null | head -10 || log_error "Cannot get port info"
}
