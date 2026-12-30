#!/usr/bin/env bash
set -euo pipefail

BIN_OUT="/usr/local/bin/bloodvpn"

echo "[1/3] Building native BloodVPN binary..."
blood build bloodvpn.main -o ./bloodvpn

echo "[2/3] Installing root-owned binary to $BIN_OUT..."
sudo install -o root -g wheel -m 0755 ./bloodvpn "$BIN_OUT"

echo "[3/3] Installing and starting launchd daemon (com.bloodvpn.daemon)..."
sudo "$BIN_OUT" service install --ui-port 41642

echo ""
echo "BloodVPN is now running in the background!"
echo "Open http://127.0.0.1:41642 in your browser (no sudo needed anymore)."
echo "Manage with: sudo bloodvpn service status | stop | uninstall"
