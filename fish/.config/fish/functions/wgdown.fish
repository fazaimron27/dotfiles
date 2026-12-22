function wgdown --wraps='sudo wg-quick down' --description 'alias wgdown=sudo wg-quick down'
    if test (count $argv) -eq 0
        echo "Usage: wgdown <interface>"
        return 1
    end

    sudo wg-quick down $argv
end
