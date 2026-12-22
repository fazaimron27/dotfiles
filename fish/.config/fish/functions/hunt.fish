function hunt --wraps='sudo dnf search' --description 'alias hunt=sudo dnf search'
    if test (count $argv) -eq 0
        echo "Usage: hunt <term...>"
        return 1
    end

    sudo dnf search $argv
end
