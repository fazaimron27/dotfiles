function scope --wraps='sudo dnf info' --description 'alias scope=sudo dnf info'
    if test (count $argv) -eq 0
        echo "Usage: scope <package...>"
        return 1
    end

    sudo dnf info $argv
end
