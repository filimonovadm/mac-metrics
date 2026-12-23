#!/bin/sh
# Builds the sensor reader and installs a launch agent that runs every minute.
set -eu
NAME=grafana-mac-temperature-and-apps
LABEL="com.user.$NAME"
DIR=$(cd "$(dirname "$0")" && pwd)
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

[ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] || { echo "Apple Silicon Mac required." >&2; exit 1; }
xcrun --find clang >/dev/null 2>&1 || { echo "No compiler found. Run: xcode-select --install" >&2; exit 1; }

xcrun clang -fobjc-arc -O2 -framework Foundation -framework IOKit \
  "$DIR/read-temperature-sensors.m" -o "$DIR/read-temperature-sensors"
mkdir -p "$DIR/out" "$HOME/Library/LaunchAgents"
"$DIR/$NAME.sh"

rm -f "$PLIST"
plutil -create xml1 "$PLIST"
plutil -insert Label -string "$LABEL" "$PLIST"
plutil -insert ProgramArguments -array "$PLIST"
plutil -insert ProgramArguments.0 -string "$DIR/$NAME.sh" "$PLIST"
plutil -insert StartInterval -integer 60 "$PLIST"
plutil -insert RunAtLoad -bool true "$PLIST"
plutil -insert ProcessType -string Background "$PLIST"

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "Done. Metrics are updated every minute: $DIR/out/mac.prom"
echo "Now point Alloy at $DIR/out (see alloy/config-example.alloy)"
