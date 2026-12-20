# PiaPia terminal mode for zsh. Add to ~/.zshrc:   source /path/to/piapia/integrations/shell/piapia.zsh
# Tells PiaPia (a local file, read by PiaPia only) when a command starts and how it ended.
# Secret-looking commands are reduced to "<first word> [hidden]". Does nothing while PiaPia isn't running.
__piapia_dir="${XDG_RUNTIME_DIR:-/tmp}/piapia"
__piapia_cmd=""
__piapia_clean() {
  local c="$1"
  if [[ "${c:l}" =~ '(pass(wd|word)?|token|secret|api[_-]?key|auth|bearer|private|credential|\.env|ssh-add|gpg)' ]] \
     || [[ "$c" =~ '^(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*=' ]]; then
    c="${c%% *} [hidden]"
  fi
  c=${c//\\/\\\\}; c=${c//\"/\\\"}; c=${c//$'\t'/ }; c=${c//$'\n'/ }
  print -r -- "$c"
}
__piapia_preexec() {
  __piapia_cmd="$1"
  [[ -d "$__piapia_dir" ]] || return
  print -r -- "{\"k\":\"start\",\"c\":\"$(__piapia_clean "$1")\"}" >> "$__piapia_dir/events.jsonl"
}
__piapia_precmd() {
  local x=$?
  [[ -n "$__piapia_cmd" && -d "$__piapia_dir" ]] || return
  print -r -- "{\"k\":\"cmd\",\"c\":\"$(__piapia_clean "$__piapia_cmd")\",\"x\":$x}" >> "$__piapia_dir/events.jsonl"
  __piapia_cmd=""
}
autoload -Uz add-zsh-hook
add-zsh-hook preexec __piapia_preexec
add-zsh-hook precmd __piapia_precmd
