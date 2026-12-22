function toss --wraps='sudo dnf remove' --description 'alias toss=sudo dnf remove'
    if test (count $argv) -eq 0
        echo "Usage: toss <package...>"
        return 1
    end

    sudo dnf remove $argv
end
