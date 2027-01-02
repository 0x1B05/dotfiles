#!/bin/bash
#  _____ _                     _     _  __ _   
# |_   _(_)_ __ ___   ___  ___| |__ (_)/ _| |_ 
#   | | | | '_ ` _ \ / _ \/ __| '_ \| | |_| __|
#   | | | | | | | | |  __/\__ \ | | | |  _| |_ 
#   |_| |_|_| |_| |_|\___||___/_| |_|_|_|  \__|
#                                              

sleep 1
clear
figlet "Timeshift"

_isInstalled() {
    pacman -Q "$1" >/dev/null 2>&1
}

if _isInstalled "timeshift"; then
    echo ":: Timeshift is already installed"
else
    if gum confirm "DO YOU WANT TO INSTALL Timeshift now?"; then
        paru -S timeshift
    fi
fi
if [[ -d /boot/grub ]] && _isInstalled "grub-btrfs"; then
    echo ":: grub-btrfs is already installed"
elif [[ -d /boot/grub ]]; then
    echo ":: grub-btrfs is required to select a snapshot on grub bootloader."
    if gum confirm "DO YOU WANT TO INSTALL grub-btrfs now?"; then
        paru -S grub-btrfs
    fi
fi
sleep 3
