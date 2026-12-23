#!/bin/sh
# Removes the launch agent. Project files are left in place.
LABEL=com.user.grafana-mac-temperature-and-apps
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
echo "Removed. Delete the textfile block from your Alloy config yourself."
