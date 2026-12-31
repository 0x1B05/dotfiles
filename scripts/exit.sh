#!/bin/bash

if [ "$XDG_CURRENT_DESKTOP" = "niri" ]; then
    niri msg action quit
elif command -v hyprshutdown >/dev/null 2>&1; then
    hyprshutdown
elif command -v wlogout >/dev/null 2>&1; then
    wlogout
else
    hyprctl dispatch exit
fi
