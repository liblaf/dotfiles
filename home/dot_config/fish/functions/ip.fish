function ip --wraps='ip'
    if status is-interactive
        command ip -color=auto $argv
    else
        command ip $argv
    end
end
