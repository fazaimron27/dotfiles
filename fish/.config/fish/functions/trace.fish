function trace --wraps='sudo dnf provides' --description 'alias trace=sudo dnf provides'
    if test (count $argv) -eq 0
        echo "Usage: trace <file-or-path>"
        return 1
    end

    sudo dnf provides $argv
end
