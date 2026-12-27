# Script Paths
SCRIPT_PATH=${${(%):-%x}:A:h}
ZSH_CACHE="$XDG_CACHE_HOME/zsh"
ZSH_STATE="$XDG_STATE_HOME/zsh"
[[ -d $ZSH_CACHE && -d $ZSH_STATE ]] || mkdir -p "$ZSH_CACHE" "$ZSH_STATE"

# Path (Re-assert After macOS `path_helper`)
typeset -U path
path=("$HOME/.local/bin" ${:-"$HOME/.local/bin/coreutils"}(N) $path)
export PATH

# Cache Tool Output until Binary Updates
_cache_init() {
  local cache="$ZSH_CACHE/$1.zsh" bin="${commands[$2]:A}"
  (($+commands[$2] || $+functions[$2])) || return
  [[ ! -f $cache || (-n $bin && $bin -nt $cache) ]] && {
    "${@:2}" >|"$cache"
    zcompile "$cache"
  }
  source "$cache"
}

# Load Mise First to Access Real Binaries
_cache_init mise mise activate zsh

# ZSH Options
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
[[ -t 0 ]] && stty -ixon <$TTY >$TTY

# Completions
autoload -Uz compinit
() {
  local dump="$ZSH_CACHE/zcompdump"
  [[ -f $dump ]] && compinit -C -d "$dump" || compinit -d "$dump"
  if [[ ! -f $dump.zwc || -n $dump(#qN.mw+1) ]] && mkdir "$dump.lock" 2>/dev/null; then
    {
      trap 'rmdir "$dump.lock" 2>/dev/null' EXIT
      compinit -d "$dump" && zcompile "$dump"
    } &|
  fi
}

# Plugins
_cache_init zoxide zoxide init zsh
_cache_init antidote antidote bundle <<-PLUGINS
	zsh-users/zsh-autosuggestions
	zsh-users/zsh-syntax-highlighting
PLUGINS

# Aliases & Prompt
source "$SCRIPT_PATH/aliases"
source "$SCRIPT_PATH/prompt"

# FZF Settings
if (($+commands[fzf])); then
  local fzf_cmd=''
  if (($+commands[fd])); then
    fzf_cmd='fd --type %s --hidden --follow --strip-cwd-prefix --exclude ".git/" --exclude "node_modules/"'
    export FZF_DEFAULT_COMMAND="${fzf_cmd/\%s/file}" \
      FZF_ALT_C_COMMAND="${fzf_cmd/\%s/directory}"
  elif (($+commands[rg])); then
    export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!{.git,node_modules}/"'
  fi

  export FZF_DEFAULT_OPTS='--info=inline-right --margin=1,2 --no-separator --no-scrollbar' \
    FZF_ALT_C_OPTS='--preview="ls -1 --almost-all --classify --color=always --group-directories-first --literal {}"' \
    FZF_CTRL_T_OPTS="--preview='${${commands[bat]:+bat --color=always}:-cat} {}'" \
    FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  unset fzf_cmd

  [[ -f "$SCRIPT_PATH/fzf-completion" ]] && source "$SCRIPT_PATH/fzf-completion"
  _cache_init fzf fzf --zsh
fi

# Clean Up
unset SCRIPT_PATH ZSH_CACHE ZSH_STATE
unfunction _cache_init
