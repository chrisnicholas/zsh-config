# starship draws the main prompt; zsh draws the transient one left behind after Enter.
# Without starship, or on a dumb terminal, keep zsh's default prompt.
[[ $TERM != dumb ]] && (( $+commands[starship] )) || return 0

# Show the machine's name everywhere except on the Mac I'm sitting at. Starship's own
# check needs SSH_CONNECTION, which may be missing in Rex tabs on remote machines.
[[ $OSTYPE != darwin* || -n $SSH_CONNECTION ]] && export PROMPT_SHOW_HOST=1

export STARSHIP_CONFIG=$STARSHIP_MAIN_PROMPT
eval "$(starship init zsh)"
unset RPROMPT # no right_format, so this only cost an extra starship run per prompt

# Clear the screen and redraw. Erasing the prompt first keeps it out of the
# scrollback in terminals that save the screen on clear.
clear-screen-clean() {
  local prompt_height=2
  print -n "\e[${prompt_height}F\e[0J"
  print -n "\e[H\e[2J"
  zle .reset-prompt
}
zle -N clear-screen-clean
bindkey '^L' clear-screen-clean

# Collapse the finished prompt to a rule, the time Enter was pressed and a dim ❯.
transient-prompt() {
  local main=$PROMPT now=${(%):-%D{%l:%M:%S %p}}
  local -i width=$(( COLUMNS - $#now - 4 ))
  (( width < 0 )) && width=0
  {
    PROMPT=$'\n'"%F{8}${(l:width::─:):-} "$'\uf43a'" ${now}%f"$'\n'"%F{8}❯%f "
    zle .reset-prompt
  } always {
    # Ctrl-C can land mid-redraw; without this the transient prompt sticks.
    PROMPT=$main
    TRY_BLOCK_ERROR=0 TRY_BLOCK_INTERRUPT=0
  }
}

zle-line-init() {
  (( $+terminfo[smkx] )) && echoti smkx
  emulate -L zsh
  [[ $CONTEXT == start ]] || return 0

  while true; do
    zle .recursive-edit
    local -i ret=$?
    [[ $ret == 0 && $KEYS == $'\4' ]] || break
    [[ -o ignore_eof ]] || exit 0
  done

  transient-prompt

  if (( ret )); then
    zle .send-break
  else
    zle .accept-line
  fi
  return ret
}

zle-line-finish() {
  (( $+terminfo[rmkx] )) && echoti rmkx
}

# Both must be registered: zsh ignores a plain function with these names.
zle -N zle-line-init
zle -N zle-line-finish
