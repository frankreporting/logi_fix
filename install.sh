#!/bin/zsh
# Builds logi_fix and runs it at login. Run again after changing logi_fix.swift.
set -euo pipefail
here="${0:A:h}"
label="com.brianfrank.logi-fix"
app="$HOME/Library/Application Support/logi_fix"
plist="$HOME/Library/LaunchAgents/$label.plist"
log="$HOME/Library/Logs/logi_fix.log"

mkdir -p "$app"
swiftc -O "$here/logi_fix.swift" -o "$app/logi_fix"

cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key><array><string>$app/logi_fix</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Standard</string>
  <key>StandardOutPath</key><string>$log</string>
  <key>StandardErrorPath</key><string>$log</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "Installed. Log: $log"
