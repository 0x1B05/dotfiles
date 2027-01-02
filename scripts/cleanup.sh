#!/bin/bash
clear
cat <<"EOF"
  ____ _                                
 / ___| | ___  __ _ _ __    _   _ _ __  
| |   | |/ _ \/ _` | '_ \  | | | | '_ \ 
| |___| |  __/ (_| | | | | | |_| | |_) |
 \____|_|\___|\__,_|_| |_|  \__,_| .__/ 
                                 |_|    

EOF

orphans=$(pacman -Qtdq || true)
if [ -n "$orphans" ]; then
    # shellcheck disable=SC2086
    sudo pacman -Rns $orphans
else
    echo ":: No orphan packages to remove."
fi

paru -Scc
