#!/usr/bin/env bash
set -euo pipefail

# Commands this menu relies on. See README.md for installation notes.
REQUIRED_COMMANDS=(cyberghostvpn openvpn jq curl ip)

check_dependencies() {
  local missing=()
  local cmd

  for cmd in "${REQUIRED_COMMANDS[@]}"; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      missing+=("$cmd")
    fi
  done

  if (( ${#missing[@]} > 0 )); then
    echo "Faltan dependencias: ${missing[*]}" >&2
    echo "Instálalas antes de continuar (ver README.md)." >&2
    exit 1
  fi
}

show_status_details() {
  local server

  # cyberghostvpn --status exits non-zero when there is no active connection,
  # so failures are tolerated instead of aborting the menu.
  server=$(pgrep -a openvpn 2>/dev/null \
    | grep -oE -- "--remote [^ ]+" \
    | awk '{print $2}' \
    | head -1 || true)

  if [ -n "$server" ]; then
    echo "Servidor: $server ($(echo "$server" | cut -d- -f1))"
  else
    echo "Sin conexión OpenVPN"
  fi

  ip -brief addr show tun0 2>/dev/null || true
  curl -s --max-time 8 https://ipinfo.io/json \
    | jq -r '"IP pública: \(.ip) - \(.city), \(.country) - \(.org)"' \
    || echo "No se pudo consultar la IP pública"
}

connect_country() {
  local code

  read -rp "Código de país ISO 3166-1 alpha-2 (Enter = ES): " code || return 0
  code=${code:-ES}
  code=${code^^}

  if ! [[ $code =~ ^[A-Z]{2}$ ]]; then
    echo "Código inválido: usa dos letras, por ejemplo ES, FR, DE." >&2
    return 0
  fi

  echo
  sudo cyberghostvpn --country-code "$code" --connect \
    || echo "No se pudo conectar con el código $code." >&2
}

main() {
  local option

  check_dependencies

  while :; do
    clear
    echo "════════════════════════════"
    echo "     CyberGhost VPN"
    echo "═══════════════════════════"
    cyberghostvpn --status || true
    echo
    echo "  1) Activar (elegir país, ISO, ES por defecto)"
    echo "  2) Desactivar"
    echo "  3) Estado detallado"
    echo "  4) Salir"
    echo
    read -rp "Elige una opción [1-4]: " option || exit 0
    case $option in
      1) echo; connect_country ;;
      2) echo; sudo cyberghostvpn --stop ;;
      3) echo; show_status_details ;;
      4) exit 0 ;;
      *) echo "Opción no válida" ;;
    esac
    echo
    read -rp "Pulsa Enter para volver al menú..." _ || exit 0
  done
}

main "$@"
