function pj
    commandline -f repaint
    set session (fd --color=always -d 1 -t d --hidden . ~/Code/Projects ~/Work/Code/Projects ~/Code/Projects/ipecs-connect 2>/dev/null | fzf --ansi)
    and commandline $cmd
    set fzf_status $status

    if test $fzf_status -eq 0
        clear
        cd $session
    end
end
