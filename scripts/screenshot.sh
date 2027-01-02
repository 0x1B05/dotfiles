#!/usr/bin/env bash

set -euo pipefail

# Act on the current clipboard image (e.g. captured via niri's built-in screenshot).
# Usage: screenshot.sh [edit|pin]

types=$(wl-paste --list-types 2>/dev/null || true)
mime=""
if grep -qx 'image/png' <<<"$types"; then
    mime="image/png"
else
    mime=$(grep -m1 '^image/' <<<"$types" || true)
fi

if [[ -z "$mime" ]]; then
    notify-send -u low "Screenshot" "No image in clipboard"
    exit 0
fi

action="${1:-}"
if [[ -z "$action" ]]; then
    choice=$(printf '%s\n' "Edit (satty)" "Pin to screen" | \
        "$HOME/dotfiles/scripts/fuzzel.sh" \
            --dmenu \
            --lines 2 \
            --width 26 \
            --no-icons \
            --prompt "Clipboard Image" || true)
    case "$choice" in
        "Edit (satty)") action="edit" ;;
        "Pin to screen") action="pin" ;;
        *) exit 0 ;;
    esac
fi

tmp=$(mktemp /tmp/screenshot-clip.XXXXXX.png)
trap 'rm -f "$tmp"' EXIT

if [[ "$mime" == "image/png" ]]; then
    wl-paste --no-newline -t "$mime" >"$tmp"
else
    wl-paste --no-newline -t "$mime" | magick - png:"$tmp"
fi

if [[ ! -s "$tmp" ]]; then
    notify-send -u critical "Screenshot" "Failed to read image from clipboard"
    exit 1
fi

case "$action" in
    edit)
        mkdir -p "$HOME/Pictures/screenshots"
        satty -f "$tmp"
        ;;
    pin)
        swayimg_args=(
            --appid "swayimg_pin"
            --execute='swayimg.text.visible = false'
        )
        if size=$(identify -format '%w,%h' "$tmp" 2>/dev/null) && [[ -n "$size" ]]; then
            swayimg_args+=(--size="$size")
        fi
        swayimg "${swayimg_args[@]}" "$tmp"
        ;;
    *)
        printf 'usage: %s [edit|pin]\n' "${0##*/}" >&2
        exit 1
        ;;
esac
