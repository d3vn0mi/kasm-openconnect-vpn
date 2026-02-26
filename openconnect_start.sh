#!/usr/bin/env bash
set -euo pipefail

LOG=/dockerstartup/vpn_start.log
exec > >(tee -a "$LOG") 2>&1

: "${VPN_HOST:?Set VPN_HOST (e.g. vpn.example.com)}"
: "${VPN_USER:?Set VPN_USER}"
# Prefer secrets/file-mapping for the password instead of env var when possible.
VPN_PASS="${VPN_PASS:-}"

echo "[+] Starting openconnect to ${VPN_HOST} as ${VPN_USER}"

# vpnc-script is typically installed at /etc/vpnc/vpnc-script with vpnc-scripts
VPNC_SCRIPT="/etc/vpnc/vpnc-script"
if [[ ! -x "$VPNC_SCRIPT" ]]; then
  echo "[-] vpnc-script not found/executable at $VPNC_SCRIPT"
  exit 1
fi

# If you use a password file mapped into the container, set VPN_PASS_FILE=/path/to/file
if [[ -n "${VPN_PASS_FILE:-}" && -f "${VPN_PASS_FILE:-}" ]]; then
  VPN_PASS="$(cat "$VPN_PASS_FILE")"
fi

if [[ -z "$VPN_PASS" ]]; then
  echo "[-] No VPN_PASS or VPN_PASS_FILE provided. Exiting."
  exit 1
fi

# Run in background, keep logs in vpn_start.log
# Add any extra args you need via VPN_EXTRA_ARGS
VPN_EXTRA_ARGS="${VPN_EXTRA_ARGS:-}"

printf '%s\n' "$VPN_PASS" | openconnect "$VPN_HOST" \
  --protocol=anyconnect \
  --user="$VPN_USER" \
  --passwd-on-stdin \
  --script="$VPNC_SCRIPT" \
  --background \
  --pid-file /run/openconnect.pid \
  $VPN_EXTRA_ARGS

echo "[+] openconnect started (pid file: /run/openconnect.pid)"
echo "[i] View logs: tail -f $LOG"
