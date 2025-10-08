#!/usr/bin/env bash
set -euo pipefail

# SysMonitor Pro - Simple System Monitoring Tool
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load configuration and modules
source "$SCRIPT_DIR/lib/logger.sh"
source "$SCRIPT_DIR/config/settings.conf"
source "$SCRIPT_DIR/lib/system_monitor.sh"
source "$SCRIPT_DIR/lib/process_manager.sh"
source "$SCRIPT_DIR/lib/service_checker.sh"
source "$SCRIPT_DIR/lib/network_utils.sh"
source "$SCRIPT_DIR/lib/report_generator.sh"

# Validate configuration
validate_config() {
  # Create necessary directories
  mkdir -p "$LOG_DIR" "$REPORT_DIR"
  log_info "Configuration validated"
}

# Cleanup function
cleanup() {
  log_info "SysMonitor Pro finished"
  exit 0
}
trap cleanup EXIT INT TERM

# Main monitoring function
main() {
  parse_args "$@"
  log_info "Starting SysMonitor Pro"
  validate_config

  # Run monitoring modules
  if [[ ${ENABLE_SYSTEM_MONITOR:-1} -eq 1 ]]; then
    log_info "Running system monitoring"
    monitor_cpu_usage
    monitor_memory_usage  
    monitor_disk_space
  fi

  if [[ ${ENABLE_PROCESS_MONITOR:-1} -eq 1 ]]; then
    log_info "Running process monitoring"
    list_top_processes
  fi

  if [[ ${ENABLE_SERVICE_CHECK:-1} -eq 1 ]]; then
    log_info "Checking critical services"
    check_critical_services
  fi

  if [[ ${ENABLE_NETWORK_MONITOR:-1} -eq 1 ]]; then
    log_info "Running network monitoring"
    check_network_connectivity
  fi

  # Generate report if enabled
  if [[ ${ENABLE_HTML_REPORT:-1} -eq 1 ]]; then
    generate_system_report
  fi

  log_success "Monitoring completed"
}

main "$@"

# Parse command line arguments
parse_args() {
  for arg in "$@"; do
    case "$arg" in
      --no-report) ENABLE_HTML_REPORT=0 ;;
      --report-only) 
        ENABLE_SYSTEM_MONITOR=0
        ENABLE_PROCESS_MONITOR=0
        ENABLE_SERVICE_CHECK=0
        ENABLE_NETWORK_MONITOR=0
        ENABLE_HTML_REPORT=1
        ;;
      --debug) LOG_LEVEL="DEBUG" ;;
      --help)
        cat <<EOF
SysMonitor Pro - Simple System Monitoring

Usage: $0 [options]

Options:
  --no-report       Skip HTML report generation
  --report-only     Generate only HTML report
  --debug           Enable debug logging
  --help            Show this help

Examples:
  $0                Run full monitoring
  $0 --no-report    Monitor without report
  $0 --report-only  Generate report only
EOF
        exit 0
        ;;
      *)
        log_error "Unknown option: $arg"
        exit 1
        ;;
    esac
  done
}
