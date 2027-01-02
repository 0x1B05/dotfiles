# ~/.bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

PS1='[\u@\h \W]\$ '

export EDITOR=nvim
export PATH="$HOME/.local/bin:/usr/lib/ccache/bin:$PATH"

# Aliases
alias c='clear'
alias v='$EDITOR'
alias vim='nvim'
alias ls='ls --color=auto'
alias ll='ls -lhk --color=auto'
alias la='ls -a --color=auto'
alias mv='mv -i'
alias mkdir='mkdir -p'
alias df='df -h'
alias dot='cd ~/dotfiles'
alias lg='lazygit'
alias t='tmux'
alias ta='tmux a'
alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias cleanup='~/dotfiles/scripts/cleanup.sh'
alias ts='~/dotfiles/scripts/snapshot.sh'

# Pywal sequences (if generated)
[[ -f "$HOME/.cache/wal/sequences" ]] && cat "$HOME/.cache/wal/sequences"

# Starship prompt
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"
