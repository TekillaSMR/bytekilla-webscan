#!/usr/bin/env bash
# BYTEKILLA WebScan - Uso ético: sólo con permiso explícito.
# Autor: ByteKilla (Sebastian) / alias
# Aviso: El autor no se hace responsable del uso indebido de esta herramienta.

set -euo pipefail

# ===== Colores =====
RST='\e[0m'; B='\e[1m'
G='\e[32m'; Y='\e[33m'; C='\e[36m'; R='\e[31m'; M='\e[35m'

# ===== Título =====
title() {
  clear
  if command -v figlet >/dev/null 2>&1; then
    figlet -w 120 "BYTEKILLA"
  else
    cat <<'EOF'
██████╗ ██╗   ██╗████████╗███████╗██╗  ██╗██╗██╗     ██╗      █████╗
██╔══██╗██║   ██║╚══██╔══╝██╔════╝██║ ██╔╝██║██║     ██║     ██╔══██╗
██████╔╝██║   ██║   ██║   █████╗  █████╔╝ ██║██║     ██║     ███████║
██╔══██╗██║   ██║   ██║   ██╔══╝  ██╔═██╗ ██║██║     ██║     ██╔══██║
██║  ██║╚██████╔╝   ██║   ███████╗██║  ██╗██║███████╗███████╗██║  ██║
╚═╝  ╚═╝ ╚═════╝    ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝╚══════╝╚══════╝╚═╝  ╚═╝
EOF
  fi
  echo -e "${M}${B}ByteKilla WebScan${RST}  ${C}— Auditoría básica de sitios web${RST}\n"
}

# ===== Aviso Legal =====
disclaimer() {
  echo -e "${R}${B}[!] Aviso Legal${RST}"
  echo -e "${Y}Esta herramienta es para fines educativos y de auditoría autorizada.${RST}"
  echo -e "${Y}El autor NO se hace responsable del uso indebido que se le pueda dar.${RST}"
  echo -e "${Y}Utilízala únicamente en sistemas tuyos o con permiso explícito.${RST}\n"
}

# ===== Utils =====
sanitize() { sed -E 's~https?://~~; s~/.*~~' <<<"$1" | tr -d ' '; }
pause() { echo; read -rp "Presiona Enter para continuar…"; }
need() { command -v "$1" >/dev/null 2>&1 || echo -e "${Y}Aviso:${RST} falta ${B}$1${RST}."; }
resolve_ip() {
  local h="$1" ip=""
  ip=$(getent ahosts "$h" 2>/dev/null | awk '/STREAM/ {print $1; exit}') || true
  [[ -z "$ip" ]] && ip=$(host "$h" 2>/dev/null | awk '/has address/ {print $4; exit}') || true
  [[ -n "$ip" ]] && echo "$ip"
}

# ===== Módulos =====
mod_whois()   { need whois;   echo -e "${C}${B}[*] WHOIS de${RST} ${B}$OBJ${RST}"; whois "$OBJ" | egrep -i 'Domain|Name Server|Registrar|Expiry|Creation' || true; }
mod_dns()     { need host;    echo -e "${C}${B}[*] DNS lookup de${RST} ${B}$OBJ${RST}"; host "$OBJ" || true; }
mod_whatweb() { need whatweb; echo -e "${C}${B}[*] Tecnologías (WhatWeb)${RST}"; whatweb "$OBJ" || true; }
mod_nmap() {
  need nmap; local ip; ip="$(resolve_ip "$OBJ" || true)"
  if [[ -z "${ip:-}" ]]; then echo -e "${R}No se pudo resolver IP para${RST} $OBJ"; return; fi
  echo -e "${C}${B}[*] Nmap (top 1000 puertos) sobre${RST} ${B}$ip${RST}"
  nmap -Pn -T4 -sS --top-ports 1000 "$ip" || true
}
mod_nikto()   { need nikto;   echo -e "${C}${B}[*] Nikto contra${RST} ${B}$OBJ${RST}"; nikto -h "$OBJ" || true; }
mod_headers() { need curl;    echo -e "${C}${B}[*] Encabezados de seguridad HTTP${RST}"; curl -ksI "https://$OBJ" | egrep -i 'Server|X-Frame-Options|X-Content-Type-Options|Strict-Transport-Security|Content-Security-Policy|Referrer-Policy' || true; }
mod_trace()   { need curl;    echo -e "${C}${B}[*] Probar HTTP TRACE${RST}"; code=$(curl -ks -X TRACE -o /dev/null -w "%{http_code}" "https://$OBJ" || true); [[ "$code" == "200" ]] && echo -e "${R}[!] TRACE habilitado.${RST}" || echo -e "${G}[OK] TRACE no habilitado (HTTP $code).${RST}"; }
mod_full()    { mod_whois; echo; mod_dns; echo; mod_whatweb; echo; mod_nmap; echo; mod_nikto; echo; mod_headers; echo; mod_trace; }

# ===== Menú =====
menu() {
  title
  echo -e "${B}Objetivo:${RST} $OBJ\n"
  echo -e "${G}01${RST}) WHOIS"
  echo -e "${G}02${RST}) DNS lookup"
  echo -e "${G}03${RST}) WhatWeb (tecnologías)"
  echo -e "${G}04${RST}) Nmap (top 1000 puertos)"
  echo -e "${G}05${RST}) Nikto (vulns comunes)"
  echo -e "${G}06${RST}) Encabezados de seguridad"
  echo -e "${G}07${RST}) Probar HTTP TRACE"
  echo -e "${G}08${RST}) Ejecutar TODO"
  echo -e "${R}00${RST}) Salir\n"
  read -rp "Elige una opción [00-08]: " op
  case "$op" in
    1|01) title; mod_whois;     pause ;;
    2|02) title; mod_dns;       pause ;;
    3|03) title; mod_whatweb;   pause ;;
    4|04) title; mod_nmap;      pause ;;
    5|05) title; mod_nikto;     pause ;;
    6|06) title; mod_headers;   pause ;;
    7|07) title; mod_trace;     pause ;;
    8|08) title; mod_full;      pause ;;
    0|00) echo "Bye!"; exit 0 ;;
    *) echo "Opción inválida"; sleep 1 ;;
  esac
}

# ===== Inicio =====
title
disclaimer
read -rp "Ingresa la URL o dominio (ej: ejemplo.com o https://ejemplo.com): " RAW
[[ -z "${RAW// /}" ]] && echo -e "${R}Sin objetivo. Saliendo.${RST}" && exit 1
OBJ="$(sanitize "$RAW")"

while true; do menu; done
