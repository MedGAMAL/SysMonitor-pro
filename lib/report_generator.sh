#!/usr/bin/env bash

# Simple HTML report generation
generate_system_report() {
  local report_file="$REPORT_DIR/system_report_$(date +%Y%m%d_%H%M%S).html"
  
  log_info "Generating HTML report: $report_file"
  
  cat > "$report_file" << EOF
<!DOCTYPE html>
<html>
<head>
    <title>SysMonitor Pro Report</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .header { background: #2c3e50; color: white; padding: 20px; border-radius: 5px; }
        .section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; border-radius: 5px; }
        .ok { background: #d4edda; border-color: #c3e6cb; }
        .warning { background: #fff3cd; border-color: #ffeaa7; }
        .error { background: #f8d7da; border-color: #f5c6cb; }
        pre { background: #f8f9fa; padding: 10px; border-radius: 3px; overflow-x: auto; }
    </style>
</head>
<body>
    <div class="header">
        <h1>SysMonitor Pro Report</h1>
        <p>Generated: $(date)</p>
        <p>Server: $(hostname)</p>
    </div>
    
    <div class="section">
        <h2>System Status</h2>
        <p>CPU, Memory, and Disk monitoring completed</p>
    </div>
    
    <div class="section">
        <h2>Recent Logs</h2>
        <pre>$(tail -20 "$LOG_DIR/sysmonitor.log" 2>/dev/null || echo "No logs available")</pre>
    </div>
</body>
</html>
EOF

  log_info "Report generated successfully"
}
EOF
}

add_service_status_section() {
  local buffer=""
  for svc in "${CRITICAL_SERVICES[@]}"; do
    if systemctl is-active --quiet "$svc"; then
      buffer+="<tr><td>$svc</td><td class=\"ok\">actif</td></tr>\n"
    else
      buffer+="<tr><td>$svc</td><td class=\"fail\">inactif</td></tr>\n"
    fi
  done
  cat <<EOF
<section class="section">
  <h2>Services</h2>
  <table border="1" cellspacing="0" cellpadding="4">
    <tr><th>Service</th><th>État</th></tr>
    $buffer
  </table>
</section>
EOF
}

add_network_analysis_section() {
  local ifaces ports connectivity
  ifaces=$(monitor_network_interfaces 2>/dev/null)
  ports=$(check_open_ports 2>/dev/null)
  connectivity=$(check_network_connectivity 2>&1 || true)
  cat <<EOF
<section class="section">
  <h2>Réseau</h2>
  <h3>Connectivité</h3>
  <pre>$(echo "$connectivity" | _html_escape)</pre>
  <h3>Interfaces</h3>
  <pre>$(echo "$ifaces" | _html_escape)</pre>
  <h3>Ports Ouverts</h3>
  <pre>$(echo "$ports" | _html_escape)</pre>
</section>
EOF
}

generate_system_report() {
  local ts report_file
  ts=$(date +%Y%m%d_%H%M%S)
  report_file="${REPORT_DIR}/system_report_${ts}.html"
  mkdir -p "$REPORT_DIR"
  cat > "$report_file" <<EOF
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8" />
  <title>SysMonitor Pro - Rapport</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 20px; }
    .header { background:#2c3e50; color:#fff; padding:15px; }
    .section { margin:15px 0; padding:10px; border:1px solid #ddd; }
    .ok { color: #27ae60; font-weight:bold; }
    .fail { color: #e74c3c; font-weight:bold; }
    table { border-collapse: collapse; }
    th { background:#f4f4f4; }
    pre { background:#f8f8f8; padding:8px; overflow:auto; }
  </style>
</head>
<body>
  <div class="header">
    <h1>Rapport SysMonitor Pro</h1>
    <p>Généré le: $(date)</p>
    <p>Hôte: $(hostname)</p>
  </div>
  $(add_system_metrics_section)
  $(add_process_analysis_section)
  $(add_service_status_section)
  $(add_network_analysis_section)
</body>
</html>
EOF
  log_success "Rapport généré: $report_file"
  echo "$report_file"
}
