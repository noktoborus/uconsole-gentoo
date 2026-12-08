# Use the agent published by the user manager and keep forwarded agents.
if [ -z "${SSH_AUTH_SOCK:-}" ] && [ -n "${XDG_RUNTIME_DIR:-}" ] &&
    systemctl --user start gcr-ssh-agent.socket >/dev/null 2>&1; then
    uconsole_ssh_auth_sock=$(systemctl --user show-environment 2>/dev/null |
        sed -n 's/^SSH_AUTH_SOCK=//p')
    if [ -S "$uconsole_ssh_auth_sock" ]; then
        export SSH_AUTH_SOCK="$uconsole_ssh_auth_sock"
    fi
    unset uconsole_ssh_auth_sock
fi
