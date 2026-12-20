# PiaPia terminal mode for bash. Add to ~/.bashrc:   source /path/to/piapia/integrations/shell/piapia.bash
# After each command it tells PiaPia (a local file, read by PiaPia only) what ran and how it ended.
# Secret-looking commands are reduced to "<first word> [hidden]". Does nothing while PiaPia isn't running.
__piapia_dir="${XDG_RUNTIME_DIR:-/tmp}/piapia"
__piapia_n=""
__piapia_hook() {
  local x=$? h n c
  [ -d "$__piapia_dir" ] || return $x
  h=$(HISTTIMEFORMAT= builtin history 1) || return $x
  n="${h%%[^ 0-9]*}"; n="${n// /}"
  [ -z "$n" ] || [ "$n" = "$__piapia_n" ] && return $x     # no new command (just pressed Enter)
  __piapia_n="$n"
  c=$(printf '%s' "$h" | sed -E 's/^ *[0-9]+\*? *//')
  if [[ "${c,,}" =~ (pass(wd|word)?|token|secret|api[_-]?key|auth|bearer|private|credential|\.env|ssh-add|gpg) ]] \
     || [[ "$c" =~ ^(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*= ]]; then
    c="${c%% *} [hidden]"
  fi
  c=${c//\\/\\\\}; c=${c//\"/\\\"}; c=${c//$'\t'/ }; c=${c//$'\n'/ }
  printf '{"k":"cmd","c":"%s","x":%d}\n' "$c" "$x" >> "$__piapia_dir/events.jsonl"
  return $x
}
case ";${PROMPT_COMMAND};" in *";__piapia_hook;"*) ;; *) PROMPT_COMMAND="__piapia_hook${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;; esac
