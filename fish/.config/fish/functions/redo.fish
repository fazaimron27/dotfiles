function redo --wraps='sudo dnf reinstall' --description 'alias redo=sudo dnf reinstall'
    if test (count $argv) -eq 0
        echo "Usage: redo <package...>"
        return 1
    end

    sudo dnf reinstall $argv
end
