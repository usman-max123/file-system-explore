#!/usr/bin/env bash
# ============================================================
# File    : install.sh
# Author  : Muhammad Usman Ghani <mu2355382usman@gmail.com>
# Version : 1.0
# Date    : 2026-12-06
# Purpose : One-shot setup - permissions, dirs, initial index
# ============================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

chmod +x "$SCRIPT_DIR/explore.sh"
mkdir -p "$SCRIPT_DIR/logs" "$SCRIPT_DIR/logs/reports"

echo "Building initial filesystem index..."
if [[ $EUID -eq 0 ]]; then
    bash -c "source '$SCRIPT_DIR/config/settings.conf'; source '$SCRIPT_DIR/lib/scan.sh'; build_index '$SCRIPT_DIR/logs/fs_index.cache'"
else
    echo "Not running as root - indexing only \$HOME."
    echo "Run 'sudo ./install.sh' to index the entire system."
    bash -c "source '$SCRIPT_DIR/config/settings.conf'; SCAN_ROOTS=\"\$HOME\"; source '$SCRIPT_DIR/lib/scan.sh'; build_index '$SCRIPT_DIR/logs/fs_index.cache'"
fi

echo "Installation complete."
echo "Run with: $SCRIPT_DIR/explore.sh"
