#!/bin/bash

# Cache file for holding the current wallpaper
cache_file="$HOME/.cache/current_wallpaper"
blurred="$HOME/.cache/blurred_wallpaper.png"
rasi_file="$HOME/.cache/current_wallpaper.rasi"
blur_file="$HOME/dotfiles/.settings/blur.sh"
wallpaper_dir="$HOME/Beauti/wallpaper"
thumbnail_dir="$HOME/.cache/wallpaper-thumbnails"

set_swaybg() {
    # Only replace the background managed by this niri session.
    [[ -f "$1" ]] || return 1
    if systemctl --user is-active --quiet niri-swaybg.service; then
        systemctl --user stop niri-swaybg.service || return 1
    fi
    systemd-run --user --quiet --collect --unit=niri-swaybg.service \
        --property=PartOf=graphical-session.target --service-type=exec swaybg -i "$1"
}

blur="50x30"
[ -f "$blur_file" ] && blur=$(cat "$blur_file")

current_wallpaper=
[[ -f "$cache_file" ]] && current_wallpaper=$(<"$cache_file")
[[ -f "$current_wallpaper" ]] || current_wallpaper="$wallpaper_dir/life2.jpg"

case $1 in
    "restore")
        # Login only needs the image, not a new palette or a Waybar restart.
        set_swaybg "$current_wallpaper"
        exit $?
        ;;
    "init")
        sleep 1
        selected="$current_wallpaper"
        ;;
    "select")
        sleep 0.2
        mkdir -p "$thumbnail_dir"
        selected=$(find "$wallpaper_dir" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) -print0 | sort -z -R | while IFS= read -r -d '' wallpaper_path; do
            rfile=${wallpaper_path##*/}
            thumbnail="$thumbnail_dir/$(printf '%s' "$wallpaper_path" | sha256sum | cut -d ' ' -f1).png"

            # Fuzzel's dmenu icon protocol accepts PNG/SVG, so cache JPEGs as PNG thumbnails.
            if [ ! -s "$thumbnail" ] || [ "$wallpaper_path" -nt "$thumbnail" ]; then
                if ! magick "$wallpaper_path" -thumbnail '360x220^' -gravity center -extent 360x220 "$thumbnail" 2>/dev/null; then
                    continue
                fi
            fi

            printf '%s\t%s\0icon\x1f%s\n' \
                "$rfile" \
                "$wallpaper_path" \
                "$thumbnail"
        done | "$HOME/dotfiles/scripts/fuzzel.sh" \
            --dmenu \
            --with-nth 1 \
            --accept-nth 2 \
            --minimal-lines \
            --lines 5 \
            --width 60 \
            --anchor top \
            --y-margin 65 \
            --override main.image-size-ratio=0 \
            --override main.line-height=72 \
            --override main.horizontal-pad=16 \
            --override main.vertical-pad=4 \
            --override main.inner-pad=4 \
            --placeholder "Search wallpapers")
        if [ -z "$selected" ]; then
            echo "No wallpaper selected"
            exit
        fi
        ;;
    *)
        selected="$wallpaper_dir/"
        ;;
esac

# On niri, swaybg owns the wallpaper and wal only generates the palette.
if [[ $XDG_CURRENT_DESKTOP == niri ]]; then
    wal -n -q -i "$selected" || exit 1
else
    wal -q -i "$selected" || exit 1
fi

# -----------------------------------------------------
# Load current pywal color scheme
# -----------------------------------------------------
source "$HOME/.cache/wal/colors.sh" || exit 1
echo ":: Wallpaper: $wallpaper"

# -----------------------------------------------------
# get wallpaper image name
# -----------------------------------------------------
newwall=${wallpaper##*/}

if [[ $XDG_CURRENT_DESKTOP == niri ]]; then
    set_swaybg "$wallpaper" || exit 1
else
    ~/dotfiles/waybar/launch.sh
    wal_tpl=$(<"$HOME/dotfiles/.settings/hyprpaper.tpl")
    echo "${wal_tpl//WALLPAPER/$wallpaper}" > "$HOME/dotfiles/hypr/hyprpaper.conf"

    if pgrep -x "hyprpaper" > /dev/null; then
        hyprctl hyprpaper preload "$wallpaper"
        hyprctl hyprpaper wallpaper ",$wallpaper"
    else
        hyprpaper &
    fi
fi
printf '%s\n' "$wallpaper" >"$cache_file"

if [ "$1" == "init" ]; then
    echo ":: Init"
else
    sleep 1
    notify-send "Changing wallpaper ..." "with image $newwall" -h int:value:33 -h string:x-dunst-stack-tag:wallpaper
    sleep 2
fi

# -----------------------------------------------------
# Created blurred wallpaper
# -----------------------------------------------------
if [ "$1" == "init" ]; then
    echo ":: Init"
else
    notify-send "Creating blurred version ..." "with image $newwall" -h int:value:66 -h string:x-dunst-stack-tag:wallpaper
fi

# Use quotes for paths to handle spaces
magick "$wallpaper" -resize 75% "$blurred"
echo ":: Resized to 75%"
if [ "$blur" != "0x0" ]; then
    magick "$blurred" -blur "$blur" "$blurred"
    echo ":: Blurred"
fi

# -----------------------------------------------------
# Write selected wallpaper into .cache files
# -----------------------------------------------------
echo "* { current-image: url(\"$blurred\", height); }" >"$rasi_file"

# -----------------------------------------------------
# Send notification
# -----------------------------------------------------

if [ "$1" == "init" ]; then
    echo ":: Init"
else
    notify-send "Wallpaper procedure complete!" "with image $newwall" -h int:value:100 -h string:x-dunst-stack-tag:wallpaper
fi

echo "DONE!"
