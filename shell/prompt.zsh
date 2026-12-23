PROMPT="%(?.%B%F{green}❯%f%b.%B%F{red}❯%f%b) "

if ((! $+commands[starship])); then
  RPROMPT="%B%F{cyan}%~%f%b"
  return
fi

zmodload zsh/datetime
typeset -g _fd="" _t0=0

_preexec() { _t0=$((EPOCHREALTIME * 1000)); }

_precmd() {
  local st=$? dur=""
  ((_t0)) && {
    integer ms=$((EPOCHREALTIME * 1000 - _t0))
    dur=$ms
    _t0=0
  }
  [[ -n $_fd ]] && {
    zle -F $_fd
    exec {_fd}<&-
    _fd=""
  } 2>/dev/null
  RPROMPT=""
  exec {_fd}< <(STARSHIP_SHELL=zsh starship prompt --right --status=$st --cmd-duration=$dur)
  zle -F $_fd _rprompt_done
}

_rprompt_done() {
  [[ $1 != $_fd ]] && return
  local fd=$1
  RPROMPT="$(<&$fd)"
  zle -F $fd && exec {fd}<&-
  _fd=""
  zle && zle reset-prompt
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _preexec
add-zsh-hook precmd _precmd
