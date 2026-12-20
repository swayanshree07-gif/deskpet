# PiaPia terminal mode for fish. Add to ~/.config/fish/config.fish:   source /path/to/piapia/integrations/shell/piapia.fish
# Tells PiaPia (a local file, read by PiaPia only) when a command starts and how it ended.
# Secret-looking commands are reduced to "<first word> [hidden]". Does nothing while PiaPia isn't running.
set -g __piapia_dir (set -q XDG_RUNTIME_DIR; and echo $XDG_RUNTIME_DIR; or echo /tmp)/piapia
function __piapia_clean
    set -l c (string join ' ' -- $argv)
    if string match -qir '(pass(wd|word)?|token|secret|api[_-]?key|auth|bearer|private|credential|\.env|ssh-add|gpg)' -- $c
        or string match -qr '^(set\s+-\w+\s+)?[A-Za-z_][A-Za-z0-9_]*=' -- $c
        set c (string split -m1 ' ' -- $c)[1]' [hidden]'
    end
    string replace -a '\\' '\\\\' -- $c | string replace -a '"' '\\"' | string replace -a \t ' '
end
function __piapia_preexec --on-event fish_preexec
    test -d $__piapia_dir; or return
    echo '{"k":"start","c":"'(__piapia_clean $argv)'"}' >> $__piapia_dir/events.jsonl
end
function __piapia_postexec --on-event fish_postexec
    set -l x $status
    test -d $__piapia_dir; or return
    echo '{"k":"cmd","c":"'(__piapia_clean $argv)'","x":'$x'}' >> $__piapia_dir/events.jsonl
end
