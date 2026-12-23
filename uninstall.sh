#!/bin/sh
# Останавливает сбор метрик и убирает его из автозапуска. Файлы проекта не трогает.
LABEL=com.user.grafana-mac-temperature-and-apps
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
echo "Убрано из автозапуска. Блок textfile из настроек Alloy удалите сами."
