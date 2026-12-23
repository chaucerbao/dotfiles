# Paths & XDG Dirs
ZSHRC_FILE=${0:a}
SCRIPT_PATH=${ZSHRC_FILE:h}
ZSH_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
ZSH_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh"
[[ -d $ZSH_CACHE && -d $ZSH_STATE ]] || mkdir -p "$ZSH_CACHE" "$ZSH_STATE"

# Cache tool/plugin output until binary or repo .zshrc updates
_cache_init() {
  local cache="$ZSH_CACHE/$1.zsh" bin="${commands[$2]:A}"
  [[ -z $bin ]] && return
  if [[ ! -f $cache || $bin -nt $cache || $ZSHRC_FILE -nt $cache ]]; then
    "${@:2}" >|"$cache"
  fi
  source "$cache"
}

# Options & History
setopt AUTO_CD HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS SHARE_HISTORY
HISTFILE="$ZSH_STATE/history"
HISTSIZE=5000
SAVEHIST=$HISTSIZE

# Command Line
bindkey -e
autoload -Uz edit-command-line select-word-style
zle -N edit-command-line
bindkey '\C-x\C-e' edit-command-line
select-word-style bash
[[ -t 0 ]] && stty -ixon <${TTY} >${TTY}

# Completions (24h cached + bytecode compiled)
autoload -Uz compinit
() {
  setopt local_options extended_glob
  local dump="$ZSH_CACHE/zcompdump"
  [[ ! -f $dump || -n $dump(#qN.mh+24) ]] && {
    compinit -d "$dump"
    zcompile "$dump"
  } || compinit -C -d "$dump"
}

if (($+commands[fzf])); then
  [[ -f "${SCRIPT_PATH}/fzf-completion" ]] && source "${SCRIPT_PATH}/fzf-completion"
  _cache_init fzf fzf --zsh
fi

# Plugins & Tooling (0 forks on warm startup)
_cache_init antidote antidote bundle <<-PLUGINS
	zsh-users/zsh-autosuggestions
	zsh-users/zsh-syntax-highlighting
PLUGINS
_cache_init mise mise activate zsh
_cache_init zoxide zoxide init zsh

# Aliases & Prompt
source "${SCRIPT_PATH}/aliases"
source "${SCRIPT_PATH}/prompt.zsh"

# Clean Up
unset ZSHRC_FILE SCRIPT_PATH ZSH_CACHE ZSH_STATE
unfunction _cache_init
