#!/usr/bin/env bash
set -euo pipefail

BIN_OUT="/usr/local/bin/bloodvpn"

echo "[1/4] Building native BloodVPN binary..."
blood build bloodvpn.main -o ./bloodvpn

echo "[2/4] Ensuring unprivileged bloodvpn service account..."
if ! id -u bloodvpn >/dev/null 2>&1; then
  sudo useradd --system --no-create-home --shell /usr/sbin/nologin bloodvpn
fi

echo "[3/4] Installing root-owned binary to $BIN_OUT..."
sudo install -o root -g root -m 0755 ./bloodvpn "$BIN_OUT"

echo "[4/4] Installing and starting hardened systemd service (CAP_NET_ADMIN only)..."
sudo "$BIN_OUT" service install --ui-port 41642

echo ""
echo "BloodVPN is now running in the background!"
echo "Open http://127.0.0.1:41642 in your browser (no sudo needed anymore)."
echo "Manage with: sudo bloodvpn service status | stop | uninstall"
