function purge --wraps='sudo dnf clean packages' --description 'alias purge=sudo dnf clean packages'
    sudo dnf clean packages $argv
end
