#!/bin/bash
#  ____                        _           _    
# / ___| _ __   __ _ _ __  ___| |__   ___ | |_  
# \___ \| '_ \ / _` | '_ \/ __| '_ \ / _ \| __| 
#  ___) | | | | (_| | |_) \__ \ | | | (_) | |_  
# |____/|_| |_|\__,_| .__/|___/_| |_|\___/ \__| 
#                   |_|                         
# ----------------------------------------------------- 

sleep 1
clear
figlet "Snapshot"

_isInstalled() {
    pacman -Q "$1" >/dev/null 2>&1
}

if _isInstalled "timeshift"; then
    c=$(gum input --placeholder "Enter a comment for the snapshot...")
    sudo timeshift --create --comments "$c"
    sudo timeshift --list
    if [[ -d /boot/grub ]]; then
        if ! _isInstalled "grub-btrfs"; then
            if gum confirm "DO YOU WANT TO INSTALL grub-btrfs now?"; then
                paru -S grub-btrfs
            else
                exit
            fi
        fi
        sudo grub-mkconfig -o /boot/grub/grub.cfg
    fi
    echo "DONE. Snapshot $c created!"
else
    echo "ERROR: Timeshift is not installed."
    if gum confirm "DO YOU WANT TO INSTALL Timeshift now?"; then
        paru -S timeshift
        echo
        echo ":: Timeshift has been installed. Please restart this script."
        if [[ -d /boot/grub ]] && ! _isInstalled "grub-btrfs"; then
            echo ":: grub-btrfs is required to select a snapshot on grub bootloader."
            if gum confirm "DO YOU WANT TO INSTALL grub-btrfs now?"; then
                paru -S grub-btrfs
            else
                exit
            fi
        fi
    fi
fi
