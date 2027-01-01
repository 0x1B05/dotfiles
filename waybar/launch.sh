#!/bin/bash

# Check if waybar-disabled file exists
if [ -f "$HOME/.cache/waybar-disabled" ]; then
    killall waybar
    pkill waybar
    exit 1
fi

# Quit all running waybar instances
killall waybar
pkill waybar
sleep 0.2

WAYBAR_DIR="$HOME/dotfiles/waybar"
CONF="$WAYBAR_DIR/config-niri.jsonc"
STYLE="$WAYBAR_DIR/style.css"

waybar -c "$CONF" -s "$STYLE" &
