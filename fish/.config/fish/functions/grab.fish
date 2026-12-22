function grab --wraps='sudo dnf install' --description 'alias grab=sudo dnf install'
    if test (count $argv) -eq 0
        echo "Usage: grab <package...>"
        return 1
    end

    sudo dnf install $argv
end
