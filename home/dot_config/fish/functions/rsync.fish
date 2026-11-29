function rsync --wraps='rsync'
    if status is-interactive
        command rsync --info="progress2" --archive --compress --stats --human-readable --progress --itemize-changes $argv
    else
        command rsync $argv
    end
end
