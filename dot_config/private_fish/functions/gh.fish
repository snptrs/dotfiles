# Use the snptrs account in personal dirs regardless of active gh account
function gh --wraps gh
    if string match -q -r "^($HOME/Code/Repos|$HOME/.local/share/chezmoi)/" "$PWD/"
        GH_TOKEN=(command gh auth token --user snptrs) command gh $argv
    else
        command gh $argv
    end
end
