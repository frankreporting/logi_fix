#!/bin/zsh
# Stops logi_fix and removes it from login. The log file is kept.
set -euo pipefail
label="com.brianfrank.logi-fix"
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$label.plist"
rm -rf "$HOME/Library/Application Support/logi_fix"
echo "Removed."
