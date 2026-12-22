function lift --wraps='sudo dnf upgrade --refresh' --description 'alias lift=sudo dnf upgrade --refresh'
    sudo dnf upgrade --refresh $argv
end
