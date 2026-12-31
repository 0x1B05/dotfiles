#!/bin/bash

DIR="$HOME/Pictures/screenshots/"
NAME="screenshot_$(date +%d%m%Y_%H%M%S).png"

option1="Selected area"
option2="Pin to screen (Selected area)"
option3="Fullscreen"

options="$option1\n$option2\n$option3"

set_opacity_full() {
    if [ "$XDG_CURRENT_DESKTOP" = "Hyprland" ]; then
        hyprctl keyword decoration:active_opacity 1
    fi
    sleep 0.2
}

reset_opacity() {
    if [ "$XDG_CURRENT_DESKTOP" = "Hyprland" ]; then
        hyprctl keyword decoration:active_opacity 0.9
    fi
}

geom_size() {
    local size="${1#* }"
    printf '%s\n' "${size/x/,}"
}

choice=$(printf '%s\n' "$option1" "$option2" "$option3" | \
    "$HOME/dotfiles/scripts/fuzzel.sh" --dmenu --lines 3 --width 30 --no-icons --prompt "Take Screenshot")

case $choice in
$option1)
    GEOM=$(slurp)
    if [ -n "$GEOM" ]; then
        set_opacity_full
        grim -g "$GEOM" "$DIR$NAME"
        reset_opacity
        if [ -f "$DIR$NAME" ]; then
            notify-send "Screenshot created and copied to clipboard" "Mode: Selected area"
            swappy -f "$DIR$NAME"
        fi
    fi
    ;;
$option2)
    GEOM=$(slurp)
    if [ -n "$GEOM" ]; then
        set_opacity_full
        grim -g "$GEOM" "$DIR$NAME"
        reset_opacity
        if [ -f "$DIR$NAME" ]; then
            notify-send "Screenshot pinned" "Image is pinned to screen"
            swayimg --appid "swayimg_pin" --size="$(geom_size "$GEOM")" \
                --execute='swayimg.text.visible = false' "$DIR$NAME" &
        fi
    fi
    ;;
$option3)
    sleep 0.5
    if grim "$DIR$NAME"; then
        # wl-copy <"$DIR$NAME"
        notify-send "Screenshot created and copied to clipboard" "Mode: Fullscreen"
        swappy -f "$DIR$NAME"
    else
        notify-send -u critical "Screenshot Failed" "Something went wrong"
    fi
    ;;
esac
