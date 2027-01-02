# Disable XON/XOFF flow control
stty -ixon
# env-variables
export EDITOR=nvim
export NPC_HOME=$HOME/ysyx-workbench/npc
export NEMU_HOME=$HOME/ysyx-workbench/nemu
export AM_HOME=$HOME/ysyx-workbench/abstract-machine
export NVBOARD_HOME=$HOME/ysyx-workbench/nvboard
export NAVY_HOME=$HOME/ysyx-workbench/navy-apps
export SOC_HOME=$HOME/ysyx-workbench/ysyxSoC

export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
export JRE_HOME=/usr/lib/jvm/java-17-openjdk/jre

# zoxide history directory
export XDG_CONFIG_HOME=$HOME/.config
export XDG_CACHE_HOME=$HOME/.cache
export XDG_DATA_HOME=$HOME/.local/share

export FZF_DEFAULT_COMMAND='rg --files --hidden -g "!.git" '

[[ -f ~/dotfiles/zsh/aliases.zsh ]] && source ~/dotfiles/zsh/aliases.zsh
[[ -f ~/dotfiles/zsh/scripts.zsh ]] && source ~/dotfiles/zsh/scripts.zsh
[[ -f ~/dotfiles/zsh/icons.zsh ]] && source ~/dotfiles/zsh/icons.zsh
[[ -f ~/dotfiles/zsh/history.zsh ]] && source ~/dotfiles/zsh/history.zsh

typeset -U path
path=(
    $HOME/.local/bin
    $HOME/.cargo/bin
    $HOME/.local/share/coursier/bin
    $HOME/.kimi-code/bin
    /usr/local/bin
    /usr/lib/ccache/bin
    /usr/bin
    /usr/sbin
    $path
)
export PATH

# Start ssh-agent
[[ -f ~/dotfiles/zsh/ssh-agent.zsh ]] && source ~/dotfiles/zsh/ssh-agent.zsh

autoload -U colors && colors
autoload -Uz edit-command-line

zle -N edit-command-line

function run_tmux() {
  BUFFER="tmux"
  zle accept-line
}
zle -N run_tmux

function run_yazi() {
  zle -I
  y
}
zle -N run_yazi

function run_lazygit() { lazygit }
zle -N run_lazygit

# zsh-vi-mode is required
function zvm_config() {
    ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
    ZVM_VI_HIGHLIGHT_BACKGROUND='#44475a'
    ZVM_VI_HIGHLIGHT_FOREGROUND='#f8f8f2'
    ZVM_VI_HIGHLIGHT_EXTRASTYLE='bold'
}

function zvm_after_init() {
    bindkey '\ee' edit-command-line
    bindkey '\et' run_tmux
    bindkey '\ey' run_yazi
    bindkey '\eg' run_lazygit
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
    bindkey '^[l' forward-word
    bindkey '^e' autosuggest-accept
}

function zvm_after_lazy_keybindings() {
    bindkey -M vicmd "H" vi-beginning-of-line
    bindkey -M vicmd "L" vi-end-of-line
}

# Created by Zap installer
ZAP_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zap"
[ -f "$ZAP_HOME/zap.zsh" ] && source "$ZAP_HOME/zap.zsh"

plug "zap-zsh/supercharge"
plug "zsh-users/zsh-completions"

# Load and initialise completion system (must run before fzf-tab)
autoload -Uz compinit
compinit

plug "Aloxaf/fzf-tab"
plug "wookayin/fzf-fasd"
plug "hlissner/zsh-autopair"
plug "zsh-users/zsh-autosuggestions"
plug "jeffreytse/zsh-vi-mode"
# zsh-syntax-highlighting must come after compinit and before history-substring-search
plug "zsh-users/zsh-syntax-highlighting"
plug "zsh-users/zsh-history-substring-search"

eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
