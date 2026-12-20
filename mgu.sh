#!/bin/bash
# SCOCRORO iDrive MGU diagnostic - display-only demo: makes no connections and changes nothing.
G="\033[32m"; BG="\033[1;32m"; Y="\033[33m"; C="\033[36m"; M="\033[35m"; D="\033[90m"; W="\033[97m"; RD="\033[31m"; B="\033[1m"; R="\033[0m"
T0=$SECONDS
hex() { LC_ALL=C tr -dc 'a-f0-9' </dev/urandom | head -c "$1"; }
num() { LC_ALL=C tr -dc '0-9' </dev/urandom | head -c "$1"; }
ts()  { date "+%H:%M:%S"; }
ok()  { printf "  ${D}%s${R} ${G}[  OK  ]${R} %s\n" "$(ts)" "$1"; }
inf() { printf "  ${D}%s${R} ${C}[ INFO ]${R} %s\n" "$(ts)" "$1"; }
SP=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏)
spin() { local c; for i in $(seq 1 $2); do c=${SP[i%10]}; printf "\r  ${D}%s${R} ${Y}[ %s ]${R} %s" "$(ts)" "$c$c$c$c" "$1"; sleep 0.13; done; printf "\r\033[K"; }
bar() { local w=34 f; for p in $(seq 0 4 100); do f=$((p*w/100)); printf "\r  %-24s ${G}" "$1"; [ $f -gt 0 ] && printf '█%.0s' $(seq 1 $f); printf "${D}"; [ $f -lt $w ] && printf '░%.0s' $(seq 1 $((w-f))); printf "${R} %3d%%" $p; sleep $2; done; echo; }
section() { echo; printf "${M}${B}  ▶ [%s] %s${R}\n" "$1" "$2"; printf "${D}  ────────────────────────────────────────────────────────────${R}\n"; }
row() { printf "  ${D}│${R} %-14s ${W}%s${R}\n" "$1" "$2"; }
typecmd() { printf "  ${BG}%s${R} " "$1"; local s="$2"; for ((i=0; i<${#s}; i++)); do printf "%s" "${s:i:1}"; sleep 0.035; done; echo; sleep 0.3; }
out() { printf "  ${D}%s${R}\n" "$1"; sleep 0.12; }

VIN="WBA$(LC_ALL=C tr -dc 'A-HJ-NPR-Z0-9' </dev/urandom | head -c 8)$(num 6)"
SID=$(hex 8)-$(hex 4)-$(hex 4)-$(hex 4)-$(hex 12)
IP="169.254.$((RANDOM%200+20)).$((RANDOM%200+20))"

clear
printf "${BG}"
cat <<'ART'
   ____   ____ ___   ____ ____   ___  ____   ___
  / ___| / ___/ _ \ / ___|  _ \ / _ \|  _ \ / _ \
  \___ \| |  | | | | |   | |_) | | | | |_) | | | |
   ___) | |__| |_| | |___|  _ <| |_| |  _ <| |_| |
  |____/ \____\___/ \____|_| \_\\___/|_| \_\\___/
ART
printf "${R}${W}${B}        i D R I V E   M G U   D I A G N O S T I C   S U I T E${R}\n"
printf "${D}        SCOC RO · SIMULATED DEMO · NO VEHICLE CONNECTION${R}\n"
printf "${D}  ════════════════════════════════════════════════════════════${R}\n"
for m in core.crypto enet.bridge doip.stack uds.client ssh.transport fs.verify mgu.profile report.engine; do
  printf "  ${D}[%8s]${R} loading module ${C}%-14s${R} ${G}ok${R}\n" "$(printf '%d.%04d' $((RANDOM%3)) $((RANDOM%9999)))" "$m"; sleep 0.06
done
inf "Session $SID"

section "1/8" "VEHICLE INTERFACE"
spin "Scanning for ENET interface" 14;          ok "ENET adapter found (link 100 Mbit/s, $IP)"
spin "Discovering vehicle gateway (DoIP)" 14;   ok "Gateway BDC responded on port 13400"
spin "Reading vehicle identification" 12
row "VIN" "$VIN"; row "Head unit" "MGU (HU_MGU)"; row "Platform" "iDrive 8 / ID8"; row "I-Step" "S18A-23-07-550"
ok "Vehicle identified"

section "2/8" "SECURE SHELL"
typecmd "scoc@diag:~\$" "ssh -i ~/.scoc/mgu_ed25519 root@mgu.local"
out "Authenticating with public key \"scoc-diag-ed25519\"..."
out "Last login: $(date '+%a %b %d') from 169.254.0.1"
typecmd "root@mgu:~#" "cat /etc/version"
out "MGU22-$(num 2)-$(num 2)-$(num 3)  (rel 23.07, $(hex 7))"
typecmd "root@mgu:~#" "uptime"
out " $(ts) up 3 days,  2:11,  load average: 0.42, 0.38, 0.35"
ok "Shell session established"

section "3/8" "PARTITIONS & FILESYSTEM"
for p in "p1 boot 64M" "p2 rootfs 2.1G" "p3 navigation 18G" "p4 persistence 512M" "p5 apps 4.0G" "p6 logs 1.0G"; do
  set -- $p; spin "Hashing /dev/mmcblk0$1" 5
  printf "  ${D}│${R} /dev/mmcblk0%-3s %-12s %6s  ${D}sha256:%s${R}  ${G}OK${R}\n" "$1" "$2" "$3" "$(hex 16)"
done
ok "Filesystem integrity verified (6/6)"

section "4/8" "MEMORY & eMMC"
bar "RAM test (8 GB)" 0.06
bar "eMMC surface scan" 0.06
row "eMMC health" "Life time est. 0x02 (10-20%) · Pre-EOL: Normal"
ok "Memory and storage healthy"

section "5/8" "MGU SERVICES"
for s in hmi-core navigation carplay-bridge androidauto-bridge bluetooth wifi-ap media-engine voice-assistant mgu-store connectivity; do
  printf "  ${D}│${R} %-27s ${D}pid %-5s${R} ${G}RUNNING${R}\n" "$s.service" "$((RANDOM%8000+300))"; sleep 0.18
done
ok "10/10 services running"

section "6/8" "MGU STORE APPS"
spin "Fetching MGU Store catalog" 12
for a in "Maps 2024-3|4.12.0" "CarPlay Bridge|3.8.2" "Android Auto Bridge|3.8.1" "Media Player|7.2.4" "Weather|2.1.0" "SCOC Theme Pack|1.6.3"; do
  spin "Verifying ${a%%|*}" 5
  printf "  ${D}│${R} %-22s %-8s ${D}sig:%s${R}  ${G}VERIFIED${R}\n" "${a%%|*}" "${a##*|}" "$(hex 10)"
done
ok "All apps signed and up to date"

section "7/8" "SECURITY"
spin "Validating certificate chain" 12; ok "Certificates valid (expires 2031-03-14)"
spin "Checking secure boot" 10;        ok "Secure boot chain intact"
spin "Dumping key store checksum" 6
for i in $(seq 1 14); do printf "  ${D}%08x  %s %s %s %s  %s${R}\n" $((i*16)) "$(hex 8)" "$(hex 8)" "$(hex 8)" "$(hex 8)" "$(LC_ALL=C tr -dc 'A-Za-z0-9.' </dev/urandom | head -c 16)"; sleep 0.05; done
ok "Key store consistent"

section "8/8" "FINALIZE"
spin "Generating diagnostic report" 12; ok "Report SCOC-$(hex 6 | tr a-f A-F) saved"
typecmd "root@mgu:~#" "exit"
out "Connection to mgu.local closed."
spin "Releasing ENET interface" 8;      ok "Interface released"

DUR=$((SECONDS-T0))
echo
printf "${BG}"
cat <<'BOX'
  ╔══════════════════════════════════════════════════════════╗
  ║                                                          ║
  ║       DEMO COMPLETE  ·  NO REAL VEHICLE CHECKS RUN       ║
  ║                                                          ║
  ╚══════════════════════════════════════════════════════════╝
BOX
printf "${R}${D}  Simulation steps: 8 · Real checks: 0 · Vehicle data: NONE · Duration: %ss${R}\n\n" "$DUR.$((RANDOM%10))"
