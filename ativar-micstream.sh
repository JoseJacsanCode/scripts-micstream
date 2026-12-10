#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-start}"
NOISE_MODE="${2:-}"
ATTENUATION="${3:-}"

log() {
  echo "[micstream] $*"
}

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Erro: comando '$1' não encontrado." >&2
    exit 1
  fi
}

check_pipewire() {
  require_cmd systemctl
  require_cmd pactl

  if ! pactl info 2>/dev/null | grep -qi "pipewire"; then
    echo "Aviso: o servidor de som atual não parece ser o PipeWire." >&2
    echo "O Micstream requer PipeWire (comum em Ubuntu 22.10+, Fedora 36+, Debian 12+ e Arch)." >&2
  fi

  if command -v pacman >/dev/null 2>&1 && ! pacman -Qi pipewire-audio >/dev/null 2>&1; then
    log "Instalando pipewire-audio no Arch Linux..."
    sudo pacman -S --needed pipewire-audio
  fi
}

open_firewall_udp() {
  if command -v ufw >/dev/null 2>&1 && sudo ufw status | grep -qi "active"; then
    log "Liberando portas UDP 37718-37720 no ufw..."
    sudo ufw allow 37718:37720/udp
  elif command -v firewall-cmd >/dev/null 2>&1 && sudo firewall-cmd --state >/dev/null 2>&1; then
    log "Liberando portas UDP 37718-37720 no firewalld..."
    sudo firewall-cmd --add-port=37718-37720/udp --permanent
    sudo firewall-cmd --reload
  fi
}

apply_audio_settings() {
  if [[ -n "$NOISE_MODE" ]]; then
    log "Ajustando noise-suppression=$NOISE_MODE..."
    micstream set "noise-suppression=$NOISE_MODE"
  fi
  if [[ -n "$ATTENUATION" ]]; then
    log "Ajustando attenuation-limit=$ATTENUATION..."
    micstream set "attenuation-limit=$ATTENUATION"
  fi
}

case "$ACTION" in
  start|enable)
    check_pipewire
    open_firewall_udp
    log "Habilitando e iniciando serviço do usuário micstream..."
    systemctl --user enable --now micstream
    apply_audio_settings
    log "Status atual:"
    micstream status || systemctl --user status micstream --no-pager
    ;;
  restart)
    check_pipewire
    log "Reiniciando serviço micstream..."
    systemctl --user restart micstream
    apply_audio_settings
    micstream status || true
    ;;
  stop)
    log "Parando serviço micstream..."
    systemctl --user stop micstream
    ;;
  disable)
    log "Desabilitando e parando serviço micstream..."
    systemctl --user disable --now micstream
    ;;
  status)
    micstream status || systemctl --user status micstream --no-pager
    ;;
  logs)
    journalctl --user -u micstream -f
    ;;
  *)
    cat <<'EOF'
Uso:
  ./ativar-micstream.sh [start|restart|stop|disable|status|logs] [on|off] [10-25]

Exemplos:
  ./ativar-micstream.sh start             # Ativa, inicia e mostra o status
  ./ativar-micstream.sh start on 20     # Ativa com cancelamento de ruído (20 dB)
  ./ativar-micstream.sh start off       # Ativa sem cancelamento de ruído
  ./ativar-micstream.sh status          # Verifica conexão com o celular e áudio
  ./ativar-micstream.sh logs            # Acompanha os logs em tempo real
  ./ativar-micstream.sh stop            # Para o serviço
EOF
    exit 1
    ;;
esac
