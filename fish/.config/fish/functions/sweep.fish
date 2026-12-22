function sweep --wraps='sudo dnf autoremove' --description 'alias sweep=sudo dnf autoremove'
    sudo dnf autoremove $argv
end
