#!/bin/bash
#  _   _           _       _
# | | | |_ __   __| | __ _| |_ ___  ___
# | | | | '_ \ / _` |/ _` | __/ _ \/ __|
# | |_| | |_) | (_| | (_| | ||  __/\__ \
#  \___/| .__/ \__,_|\__,_|\__\___||___/
#       |_|
# -----------------------------------------------------

set -uo pipefail

threshold_yellow=25
threshold_red=100
cache_ttl=3500
max_tooltip_lines=15

force_refresh=0
if [[ "${1:-}" == "--refresh" || "${1:-}" == "-r" ]]; then
    force_refresh=1
fi

# Waybar starts one module instance per monitor. Share a cached JSON result so
# those instances do not race checkupdates/paru during startup or hourly polls.
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/waybar"
cache_file="$cache_dir/updates.json"
lock_file="$cache_dir/updates.lock"

mkdir -p "$cache_dir"
exec 9>"$lock_file"
flock 9

if (( ! force_refresh )) && [[ -s "$cache_file" ]] && (( $(date +%s) - $(stat -c %Y "$cache_file") < cache_ttl )); then
    cat "$cache_file"
    exit 0
fi

aur_err=$(mktemp "$cache_dir/updates-aur-err.XXXXXX")
tmp_cache=$(mktemp "$cache_dir/updates-json.XXXXXX")
trap 'rm -f "$aur_err" "$tmp_cache"' EXIT

# checkupdates exits: 0 = updates available, 2 = no updates, 1 = error.
arch_out=$(checkupdates 2>/dev/null)
arch_rc=$?
arch_ok=0
if (( arch_rc == 0 || arch_rc == 2 )); then
    arch_ok=1
else
    arch_out=""
fi

# paru -Qua exits: 0 = AUR updates available, 1 with empty stderr = no AUR updates.
aur_out=$(paru -Qua 2>"$aur_err")
aur_rc=$?
aur_ok=0
if (( aur_rc == 0 )) || { (( aur_rc == 1 )) && [[ ! -s "$aur_err" ]]; }; then
    aur_ok=1
else
    aur_out=""
fi

if (( ! arch_ok || ! aur_ok )) && [[ -s "$cache_file" ]]; then
    cat "$cache_file"
    exit 0
fi

updates_arch=0
if [[ -n "$arch_out" ]]; then
    updates_arch=$(printf '%s\n' "$arch_out" | grep -c . || true)
fi

aur_filtered=""
updates_aur=0
if [[ -n "$aur_out" ]]; then
    aur_filtered=$(printf '%s\n' "$aur_out" | grep -v -F '[ignored]' | sed '/^$/d' || true)
    if [[ -n "$aur_filtered" ]]; then
        updates_aur=$(printf '%s\n' "$aur_filtered" | grep -c . || true)
    fi
fi

updates=$((updates_arch + updates_aur))

css_class="green"
if (( updates > threshold_red )); then
    css_class="red"
elif (( updates > threshold_yellow )); then
    css_class="yellow"
fi

if (( ! arch_ok && ! aur_ok )); then
    tooltip="Update check failed"
elif (( updates == 0 )); then
    if (( aur_ok )); then
        tooltip="System is up to date"
    else
        tooltip="Arch: 0  AUR: check failed"
    fi
else
    all_updates=""
    [[ -n "$arch_out" ]] && all_updates="$arch_out"
    if [[ -n "$aur_filtered" ]]; then
        [[ -n "$all_updates" ]] && all_updates+=$'\n'
        all_updates+="$aur_filtered"
    fi
    preview=$(printf '%s\n' "$all_updates" | head -n "$max_tooltip_lines")
    if (( aur_ok )); then
        header="Arch: ${updates_arch}  AUR: ${updates_aur}"
    else
        header="Arch: ${updates_arch}  AUR: check failed"
    fi
    tooltip="${header}"$'\n'"${preview}"
    if (( updates > max_tooltip_lines )); then
        tooltip+=$'\n'"... and $((updates - max_tooltip_lines)) more"
    fi
fi

json=$(jq -cn \
    --arg text "$updates" \
    --arg alt "$updates" \
    --arg tooltip "$tooltip" \
    --arg class "$css_class" \
    '{text: $text, alt: $alt, tooltip: $tooltip, class: $class}')

if (( arch_ok && aur_ok )); then
    printf '%s\n' "$json" >"$tmp_cache"
    mv "$tmp_cache" "$cache_file"
fi

printf '%s\n' "$json"
