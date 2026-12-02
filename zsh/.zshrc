# Interactive zsh. Plugins come from pacman/AUR packages; nothing is git-cloned.
[[ -o interactive ]] || return

zcache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
mkdir -p "$zcache/completions"

# --- History -----------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=200000
SAVEHIST=200000
setopt extended_history share_history hist_ignore_all_dups hist_ignore_space \
       hist_reduce_blanks hist_verify
setopt auto_cd interactive_comments no_beep

# --- Key bindings ------------------------------------------------------------
bindkey -e
autoload -U up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search      # Up: history matching the typed prefix
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[[1;5C' forward-word                  # Ctrl+Right
bindkey '^[[1;5D' backward-word                 # Ctrl+Left
bindkey '^[[H' beginning-of-line '^[[F' end-of-line '^[[3~' delete-char
bindkey '^X^E' edit-command-line                # edit the command in $EDITOR

# Esc Esc: prefix the current (or previous) command with sudo.
sudo-command-line() {
    [[ -z $BUFFER ]] && LBUFFER=$(fc -ln -1)
    [[ $BUFFER == sudo\ * ]] && LBUFFER=${LBUFFER#sudo } || LBUFFER="sudo $LBUFFER"
}
zle -N sudo-command-line
bindkey '\e\e' sudo-command-line

# --- Completion --------------------------------------------------------------
# Generated completions are cached and only rebuilt when the tool is updated,
# instead of running `kubectl completion zsh` etc. on every shell start.
cache_completion() {
    local name=$1 bin; shift
    bin=$(command -v "$name") || return
    local file="$zcache/completions/_$name"
    [[ -s $file && $file -nt $bin ]] || "$@" >| "$file" 2>/dev/null
}
cache_completion kubectl kubectl completion zsh
cache_completion helm helm completion zsh
cache_completion mise mise completion zsh
cache_completion rustup rustup completions zsh
unset -f cache_completion
fpath=("$zcache/completions" $fpath)

autoload -Uz compinit
compinit -d "$zcache/zcompdump"
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' menu no                       # fzf-tab draws the menu
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$zcache/compcache"
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons=always $realpath'

# --- Plugins (order matters: fzf-tab after compinit, highlighting last) -------
for plugin in \
    /usr/share/zsh/plugins/fzf-tab-git/fzf-tab.plugin.zsh \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
    [[ -r $plugin ]] && source "$plugin"
done
unset plugin
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# --- Tools -------------------------------------------------------------------
# eza reads file names from stdin when stdin is not a terminal, so in a script or an
# agent's shell (stdin an open pipe) a bare `ls` alias would wait forever.
alias ls='eza -a --icons=auto --group-directories-first'
alias ll='eza -al --icons=auto --group-directories-first --git'
alias lt='eza -a --tree --level=2 --icons=auto --git-ignore'
alias cat='bat --paging=never --style=plain'
alias vim=nvim

source <(fzf --zsh)                       # Ctrl+R history, Ctrl+T files, Alt+C dirs
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude .steam'
export FZF_ALT_C_OPTS="--preview 'eza -1 --color=always --icons=always {} | head -200' --preview-window=right:50%"
export FZF_DEFAULT_OPTS='--layout=reverse --border --height=60%
  --color=bg+:#313244,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc
  --color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8,selected-bg:#45475a'
[[ -n $TMUX ]] && export FZF_TMUX_OPTS='-p 80%,60%'

command -v zoxide >/dev/null && eval "$(zoxide init zsh)"     # z <dir>, zi = interactive
command -v mise >/dev/null && eval "$(mise activate zsh)"     # per-project node/go/java/...
command -v direnv >/dev/null && eval "$(direnv hook zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"

# yazi: `y` opens the file manager and cd's into the directory you quit in.
y() {
    local tmp cwd
    tmp=$(mktemp -t yazi-cwd.XXXXXX)
    yazi "$@" --cwd-file="$tmp"
    cwd=$(<"$tmp")
    [[ -n $cwd && $cwd != $PWD ]] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

# Machine-local additions that should not live in the repo.
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
