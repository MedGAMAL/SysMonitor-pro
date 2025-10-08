#!/usr/bin/env bash
LOG_DIR="${LOG_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/logs}"
mkdir -p "$LOG_DIR"

log_with_level() {
  local level="$1"; shift
  local msg="$*"
  local ts
  ts=$(date '+%Y-%m-%d %H:%M:%S')
  echo "[$ts] [$level] $msg" | tee -a "$LOG_DIR/sysmonitor.log"
  [[ "$level" == "CRITICAL" ]] && logger -p local0.err "SysMonitor: $msg"
}

log_info(){ log_with_level INFO "$@"; }
log_warning(){ log_with_level WARNING "$@"; }
log_error(){ log_with_level ERROR "$@"; }
log_critical(){ log_with_level CRITICAL "$@"; }
log_success(){ log_with_level SUCCESS "$@"; }
