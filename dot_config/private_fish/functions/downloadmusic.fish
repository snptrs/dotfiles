function downloadmusic
    if test (count $argv) -eq 0
        echo "Usage: downloadmusic <URL>"
        return 1
    end

    set -l url $argv[1]
    # Auth comes from ~/.gamdl/config.yml (set via `gamdl auth`)
    gamdl rip --no-lyrics-file "$url"
end
