#!/usr/bin/env fish
# Runs in a floating pane (see project_picker in init.lua).
# enter: open/switch to the project's session. alt-enter: new Claude worktree session.

set roots ~/Code/Projects ~/Work/Code/Projects ~/Code/Projects/ipecs-connect

set out (fd -d 1 -t d --hidden . $roots 2>/dev/null \
    | fzf --expect=alt-enter --prompt 'project> ' --header 'enter: open · ⌥enter: new worktree')
or exit 0

set key $out[1]
set dir (string trim -r -c / -- $out[2])
test -n "$dir"; or exit 0
set name (basename $dir)

if test "$key" = alt-enter
    read -P "worktree name ($name): " wt; or exit 0
    test -n "$wt"; or exit 0
    set s (rex new "$name/$wt" -c $dir --json -- claude -w $wt | jq -r .session_id)
else
    # Reuse a session already open for this project
    set s (rex ls --json | jq -r --arg l $name '.sessions[] | select(.label == $l) | .session_id' | head -1)
    if test -z "$s"
        set s (rex new $name -c $dir --json | jq -r .session_id)
    end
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
