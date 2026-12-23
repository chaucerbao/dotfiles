# XDG Base Directories
export XDG_CACHE_HOME=${XDG_CACHE_HOME:=$HOME/.cache} \
  XDG_CONFIG_HOME=${XDG_CONFIG_HOME:=$HOME/.config} \
  XDG_DATA_HOME=${XDG_DATA_HOME:=$HOME/.local/share} \
  XDG_STATE_HOME=${XDG_STATE_HOME:=$HOME/.local/state}

# Path
typeset -U path
path=(
  "$HOME/.local/bin"
  ${:-"$HOME/.local/bin/coreutils"}(N)
  ${${(M)${:-$options[interactive]$MISE_SHELL}:#off}:+${MISE_DATA_DIR:-$XDG_DATA_HOME/mise}/shims}
  $path
)
export PATH

# Tool Settings
export VISUAL=nvim \
  LESS="--RAW-CONTROL-CHARS --ignore-case" \
  BAT_CONFIG_PATH="${${(%):-%x}:A:h:h}/bat.conf" \
  RIPGREP_CONFIG_PATH="${${(%):-%x}:A:h:h}/.ripgreprc"
[[ $CPUTYPE == arm64 ]] && export DOCKER_DEFAULT_PLATFORM=linux/arm64
