function hwatch --wraps='hwatch'
    if status is-interactive
        set --function --export HWATCH '--color --line-number'
        set --function --export FORCE_COLOR 1 # ref: <https://force-color.org>
        set --function --export SYSTEMD_COLORS 1
    end
    command hwatch $argv
end
