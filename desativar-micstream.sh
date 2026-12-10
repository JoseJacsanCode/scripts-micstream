#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-disable}"

log() {
  echo "[micstream] $*"
}

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Erro: comando '$1' não encontrado." >&2
    exit 1
  fi
}

require_cmd systemctl

close_firewall_udp() {
  if command -v ufw >/dev/null 2>&1 && sudo ufw status | grep -qi "active"; then
    log "Removendo regra das portas UDP 37718-37720 no ufw..."
    sudo ufw delete allow 37718:37720/udp || true
  elif command -v firewall-cmd >/dev/null 2>&1 && sudo firewall-cmd --state >/dev/null 2>&1; then
    log "Removendo portas UDP 37718-37720 no firewalld..."
    sudo firewall-cmd --remove-port=37718-37720/udp --permanent || true
    sudo firewall-cmd --reload || true
  fi
}

case "$MODE" in
  stop)
    log "Parando o serviço micstream (permanece habilitado para próximos logins)..."
    systemctl --user stop micstream
    ;;
  disable)
    log "Parando e desabilitando o serviço micstream..."
    systemctl --user disable --now micstream
    ;;
  full)
    log "Parando, desabilitando e fechando portas UDP do firewall..."
    systemctl --user disable --now micstream
    close_firewall_udp
    ;;
  status)
    systemctl --user status micstream --no-pager || true
    ;;
  *)
    cat <<'EOF'
Uso:
  ./desativar-micstream.sh [disable|stop|full|status]

Modos:
  disable  (Padrão) Para o serviço agora e impede que inicie automaticamente no login
  stop     Apenas para o serviço agora (ele voltará a iniciar no próximo login)
  full     Desabilita o serviço e remove a liberação das portas UDP 37718-37720 no firewall
  status   Mostra o estado atual do serviço systemd
EOF
    exit 1
    ;;
esac

log "Estado atual do serviço:"
systemctl --user is-active micstream 2>/dev/null || true
systemctl --user is-enabled micstream 2>/dev/null || true
