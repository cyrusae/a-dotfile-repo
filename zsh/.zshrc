# ============================================================================
# UNIVERSAL ZSH CONFIGURATION
# ============================================================================
# This file contains settings that work across all platforms (macOS, Linux)
# OS-specific tool initialization is deferred to ~/.zshrc.macos or ~/.zshrc.linux
# which are sourced at the end of this file

# ============================================================================
# BASIC ZSH SETTINGS
# ============================================================================
# These should come first - they set fundamental shell behavior

setopt autocd              # cd by typing directory name
setopt hist_ignore_dups    # Don't save duplicate commands in history
setopt share_history       # Share history across all zsh sessions
setopt extended_glob       # Enable extended globbing (advanced pattern matching)

# History configuration
HISTSIZE=10000            # Number of commands to remember in current session
SAVEHIST=10000            # Number of commands to save to history file
HISTFILE=~/.zsh_history   # Where to save history


# ============================================================================
# ENVIRONMENT VARIABLES
# ============================================================================
# Export these before initializing tools so they see the right environment

# Path variables
# typeset -U keeps each entry once, so nested shells don't grow PATH.
# ~/.local/bin: uv, pipx and other per-user installers put binaries here.
#   Ubuntu's ~/.profile adds it, but zsh never reads ~/.profile.
# ~/.cargo/bin: Rust packages installed with cargo.
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/.cargo/bin" $path)
export PATH

# Kubernetes config
export KUBECONFIG=~/.kube/config

# Color support (ensures colors work properly, especially over SSH)
export COLORTERM=truecolor
export STARSHIP_FORCE_COLORS=1

# bat and fd go by other names on Debian and Ubuntu (batcat and fdfind,
# because of older packages that took the short names). Find whichever is
# installed. An alias alone isn't enough: MANPAGER and the fzf commands run
# outside zsh, where aliases don't exist, so they get the real name.
if (( $+commands[bat] )); then
    _bat_cmd=bat
elif (( $+commands[batcat] )); then
    _bat_cmd=batcat
    alias bat='batcat'
fi
if (( $+commands[fd] )); then
    _fd_cmd=fd
elif (( $+commands[fdfind] )); then
    _fd_cmd=fdfind
    alias fd='fdfind'
fi

# Man pages viewer - use bat for syntax-highlighted man pages (plain man if no bat)
if [[ -n "$_bat_cmd" ]]; then
    export MANPAGER="sh -c 'col -bx | $_bat_cmd -l man -p'"
fi

# fzf configuration - set BEFORE sourcing fzf so it uses these settings
# Without fd or bat, fzf falls back to its own file walker and no preview.
if [[ -n "$_fd_cmd" ]]; then
    export FZF_DEFAULT_COMMAND="$_fd_cmd --type f --hidden --follow --exclude .git"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi
if [[ -n "$_bat_cmd" ]]; then
    export FZF_DEFAULT_OPTS="--preview '$_bat_cmd --color=always --style=numbers --line-range=:500 {}'"
fi
unset _bat_cmd _fd_cmd


# ============================================================================
# ALIASES
# ============================================================================
# Define aliases before functions that might use them

# Modern CLI replacements (eza for ls)
alias ls='eza --color=always --group-directories-first'
alias ll='eza -lh --color=always --group-directories-first --git'
alias la='eza -alh --color=always --group-directories-first --git'
alias lt='eza -aT --color=always --group-directories-first'
alias l='eza -lah --color=always --group-directories-first --git'

# Colored grep
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# Custom utility aliases
alias mkdir='mkdir -p' # Always create parent directory if needed 

# kubectl shortcuts
alias k='kubectl'
alias kg='kubectl get'

alias kgp='kubectl get pods -o wide'
alias kgpa='kubectl get pods -A -o wide'

alias kgs='kubectl get svc'
alias ksvc='kubectl get svc'
alias kgsa='kubectl get svc -A'

alias kgi='kubectl get ingress'
alias kgin='kubectl get ingress'
alias kgia='kubectl get ingress -A'

alias kgn='kubectl get nodes -o wide'

# I have no trust in my own ability to remember what I shortcut this to
alias kd='kubectl describe'
alias kdes='kubectl describe'
alias kdesc='kubectl describe'

alias kl='kubectl logs'

# Once again I do not trust my memory
alias kx='kubectl exec -it'
alias kexec='kubectl exec -it'

alias kdel='kubectl delete'


# ============================================================================
# FUNCTIONS
# ============================================================================
# Functions come after aliases they might depend on

# Use etcdctl against K3s's will
etcdctl-k3s() {
  sudo etcdctl --endpoints=https://127.0.0.1:2379 \
    --cert=/var/lib/rancher/k3s/server/tls/etcd/server-client.crt \
    --key=/var/lib/rancher/k3s/server/tls/etcd/server-client.key \
    --cacert=/var/lib/rancher/k3s/server/tls/etcd/server-ca.crt \
    "$@"
}
alias use-etcdctl='etcdctl-k3s' 
# backup in case I forget the key


# ============================================================================
# TOOL INITIALIZATIONS
# ============================================================================
# Initialize tools that modify your shell environment
# These use eval because they generate shell code dynamically

# Starship prompt - makes your prompt pretty
eval "$(starship init zsh)"

# Zoxide - smart cd that learns your frecent directories
eval "$(zoxide init zsh)"


# ============================================================================
# AUTO-START TOOLS (OPTIONAL)
# ============================================================================
# These modify shell startup behavior, so they go before OS-specific config

# 1. Ensure we aren't already inside Zellij
# 2. Check if the parent process ($PPID) is mosh-server
if [[ -z "$ZELLIJ" ]]; then
    if ps -p $PPID -o comm= | grep -q "mosh-server"; then
        zellij attach -c || zellij
    fi
fi


# ============================================================================
# OS-SPECIFIC OVERRIDES
# ============================================================================
# Load platform-specific tool paths and configurations
# These files handle fzf, zsh-autosuggestions, zsh-syntax-highlighting paths

if [[ "$OSTYPE" == "darwin"* ]]; then
    [[ -f ~/.zshrc.macos ]] && source ~/.zshrc.macos
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    [[ -f ~/.zshrc.linux ]] && source ~/.zshrc.linux
fi

# Hostname-specific configuration (useful for server-specific tweaks)
[[ -f ~/.zshrc.$(hostname) ]] && source ~/.zshrc.$(hostname)
