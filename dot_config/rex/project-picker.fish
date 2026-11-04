#!/usr/bin/env fish
# Runs in a floating pane (see project_picker in init.lua).
# enter: open/switch to the project's session. alt-enter: new Claude worktree session.
# alt-w: pick one of the project's existing worktrees.

set roots ~/Code/Projects ~/Work/Code/Projects ~/Code/Projects/ipecs-connect

# Switch to the session labelled $argv[1], creating it in $argv[2] if none is open.
# Any further args are the command to run in a new session.
function open_session -a label dir
    set -l s (rex ls --json | jq -r --arg l $label '.sessions[] | select(.label == $l) | .session_id' | head -1)
    if test -z "$s"
        set -l cmd $argv[3..]
        test -n "$cmd"; and set cmd -- $cmd
        set s (rex new $label -c $dir --json $cmd | jq -r .session_id)
    end
    echo $s
end

set out (fd -d 1 -t d --hidden . $roots 2>/dev/null \
    | fzf --expect=alt-enter,alt-w --prompt 'project> ' \
        --header 'enter: open · ⌥enter: new worktree · ⌥w: worktrees')
or exit 0

set key $out[1]
set dir (string trim -r -c / -- $out[2])
test -n "$dir"; or exit 0
set name (basename $dir)

switch $key
    case alt-enter
        read -P "worktree name ($name): " wt; or exit 0
        test -n "$wt"; or exit 0
        set s (rex new "$name/$wt" -c $dir --json -- claude -w $wt | jq -r .session_id)
    case alt-w
        # Porcelain output is "worktree <path>" / "branch refs/heads/<b>" blocks; skip the first (main) one
        set wts (git -C $dir worktree list --porcelain 2>/dev/null | awk '
            /^worktree / { if (p != "" && n++) print p "\t" b; p = substr($0, 10); b = "(detached)" }
            /^branch /   { b = substr($0, 19) }
            END          { if (p != "" && n++) print p "\t" b }')
        if test (count $wts) -eq 0
            read -n1 -P "No worktrees for $name. Press any key."
            exit 0
        end
        set pick (printf '%s\n' $wts \
            | awk -F'\t' '{ n = split($1, a, "/"); print $1 "\t" a[n] "\t" $2 }' \
            | fzf --delimiter='\t' --with-nth=2,3 --prompt "$name worktree> ")
        or exit 0
        set wtdir (string split -f1 \t -- $pick)
        set s (open_session "$name/"(basename $wtdir) $wtdir claude -c)
    case '*'
        set s (open_session $name $dir)
end

test -n "$s"; or begin
    read -n1 -P 'Failed to create the session. Press any key.'
    exit 0
end

# Needs Remote Control on in Rex settings
if not rex do session.select session_id=$s >/dev/null 2>&1
    echo "Opened $name, but couldn't switch to it."
    echo 'Turn on Settings > Server > Client Info > Remote Control.'
    read -n1 -P 'Press any key.'
end
exit 0
