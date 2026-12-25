#!/usr/bin/env bash

set -u

usage() {
  cat <<'EOF'
PXVIRT Pi 5 Doctor - read-only host diagnostics

Usage:
  bash scripts/pxvirt-pi5-doctor.sh [--help]

Collects host, resource, and PXVIRT/Proxmox status using commands available on
the system. It does not make changes or transmit data.
EOF
}

if [[ $# -gt 0 ]]; then
  if [[ $# -eq 1 && ( $1 == "--help" || $1 == "-h" ) ]]; then
    usage
    exit 0
  fi
  printf 'Unknown option: %s\n\n' "$*" >&2
  usage >&2
  exit 2
fi

section() {
  printf '\n== %s ==\n' "$1"
}

run_if_available() {
  local name=$1
  shift

  if ! command -v "$name" >/dev/null 2>&1; then
    printf '[skipped: %s is not installed]\n' "$name"
    return 0
  fi

  "$@"
  local status=$?
  if [[ $status -ne 0 ]]; then
    printf '[%s exited with status %s]\n' "$name" "$status"
  fi
  return 0
}

section "Hardware and operating system"
if [[ -r /proc/device-tree/model ]]; then
  printf 'Model: '
  tr -d '\000' </proc/device-tree/model
  printf '\n'
else
  printf 'Model: [device-tree model unavailable]\n'
fi
run_if_available uname uname -a
if [[ -r /etc/os-release ]]; then
  sed -n -e 's/^PRETTY_NAME=/OS: /p' /etc/os-release
fi
run_if_available lscpu lscpu

section "PXVIRT / Proxmox version"
run_if_available pveversion pveversion --verbose

section "Memory and storage"
run_if_available free free -h
run_if_available df df -h
run_if_available lsblk lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
run_if_available pvesm pvesm status

section "Network"
run_if_available ip ip -brief address

section "Temperature and throttling"
if command -v vcgencmd >/dev/null 2>&1; then
  run_if_available vcgencmd vcgencmd measure_temp
  run_if_available vcgencmd vcgencmd get_throttled
elif [[ -r /sys/class/thermal/thermal_zone0/temp ]]; then
  awk '{ printf "CPU temperature: %.1f C\n", $1 / 1000 }' \
    /sys/class/thermal/thermal_zone0/temp
else
  printf '[temperature sensor unavailable]\n'
fi

section "Proxmox services"
for service in pve-cluster pvedaemon pveproxy pvestatd; do
  run_if_available systemctl systemctl is-active "$service"
done

section "Virtual machines and containers"
run_if_available qm qm list
run_if_available pct pct list

printf '\nDiagnostics complete. Review host and network details before sharing.\n'
