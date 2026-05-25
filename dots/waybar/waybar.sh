#!/usr/bin/env sh

# Terminate already running bar instances
killall -q waybar
killall galaxybudsclient

# Wait until the processes have been shut down
while pgrep -x waybar >/dev/null; do sleep 1; done

# Launch main
waybar
sleep 5
galaxybudsclient /StartMinimized