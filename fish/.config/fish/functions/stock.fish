function stock --wraps='sudo dnf list' --description 'alias stock=sudo dnf list'
    sudo dnf list $argv
end
