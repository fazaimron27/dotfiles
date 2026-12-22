function wgup --wraps='sudo wg-quick up' --description 'alias wgup=sudo wg-quick up'
    if test (count $argv) -eq 0
        echo "Usage: wgup <interface>"
        return 1
    end

    sudo wg-quick up $argv
end
