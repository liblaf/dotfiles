function proxy-on
    gsettings set org.gnome.system.proxy mode manual
    set --global --export http_proxy "http://$(_get_proxy_host http):$(_get_proxy_port http)"
    set --global --export HTTP_PROXY $http_proxy
    set --global --export https_proxy "http://$(_get_proxy_host https):$(_get_proxy_port https)"
    set --global --export HTTPS_PROXY $https_proxy
    set --global --export ftp_proxy "http://$(_get_proxy_host ftp):$(_get_proxy_port ftp)"
    set --global --export FTP_PROXY $ftp_proxy
    set --global --export all_proxy "http://$(_get_proxy_host socks):$(_get_proxy_port socks)"
    set --global --export ALL_PROXY $all_proxy
    set --global --export no_proxy (_get_proxy_ignore)
    set --global --export NO_PROXY $no_proxy
end

function _get_proxy_host --argument-names type
    gsettings get "org.gnome.system.proxy.$type" host |
        tr --delete \'
end

function _get_proxy_port --argument-names type
    gsettings get "org.gnome.system.proxy.$type" port
end

function _get_proxy_ignore
    set --local ignore_hosts (gsettings get org.gnome.system.proxy ignore-hosts)
    set --local stripped (string trim --left --chars "[" -- "$ignore_hosts")
    set --local stripped (string trim --right --chars "]" -- "$stripped")
    set --local parts (string split "," -- "$stripped")
    set --local unquoted
    for part in $parts
        set --append unquoted (string trim --chars ' "\'' -- "$part")
    end
    string join "," -- $unquoted
end
