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

restart_failed_service() {
  local svc="$1"
  if [[ -z "$svc" ]]; then
    log_error "restart_failed_service: service manquant"
    return 2
  fi
  if systemctl is-active --quiet "$svc"; then
    log_info "Service $svc déjà actif"
    return 0
  fi
  log_warning "Tentative de redémarrage du service $svc"
  if systemctl restart "$svc" 2>/dev/null; then
    sleep 1
    if systemctl is-active --quiet "$svc"; then
      log_success "Service $svc redémarré"
      return 0
    else
      log_error "Redémarrage $svc échoué"
      return 1
    fi
  else
    log_error "Commande restart échouée pour $svc"
    return 1
  fi
}

check_service_logs() {
  local svc="$1" lines="${2:-50}"
  if [[ -z "$svc" ]]; then
    log_error "check_service_logs: service manquant"
    return 2
  fi
  log_info "Dernières lignes journald pour $svc"
  journalctl -u "$svc" -n "$lines" --no-pager 2>/dev/null || echo "(journal non disponible)"
}

validate_service_config() {
  local svc="$1"
  if [[ -z "$svc" ]]; then
    log_error "validate_service_config: service manquant"
    return 2
  fi
  local unit_file
  unit_file=$(systemctl show -p FragmentPath "$svc" 2>/dev/null | cut -d= -f2)
  if [[ -f "$unit_file" ]]; then
    log_info "Unit file trouvé: $unit_file"
  else
    log_warning "Unit file introuvable pour $svc"
  fi
  # Optionnel: systemd-analyze verify
  if command -v systemd-analyze >/dev/null 2>&1 && [[ -f "$unit_file" ]]; then
    if systemd-analyze verify "$unit_file" 2>&1 | grep -qi "warning\|error"; then
      log_warning "Problèmes potentiels dans $unit_file"
    else
      log_info "Configuration valide pour $svc"
    fi
  fi
}
