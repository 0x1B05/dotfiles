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
STYLE="$WAYBAR_DIR/style.css"

if [ "$XDG_CURRENT_DESKTOP" = "niri" ]; then
    CONF="$WAYBAR_DIR/config-niri.jsonc"
else
    CONF="$WAYBAR_DIR/config-hyprland.jsonc"
fi

if [ ! -f "$CONF" ]; then
    CONF="$WAYBAR_DIR/config"
fi

waybar -c "$CONF" -s "$STYLE" &
