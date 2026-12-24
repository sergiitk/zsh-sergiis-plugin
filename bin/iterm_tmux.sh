#!/usr/bin/env zsh
# shellcheck shell=bash
set -euo pipefail

# Tmux tab titles in iTerm2.
# See:
# - https://iterm2.com/documentation-tmux-integration.html
# - https://gitlab.com/gnachman/iterm2/-/wikis/tmux-Integration-Best-Practices

main() {
    local session_name="${1:?"session name (arg 1) is required"}"
    local window_name="${2:?"window name (arg 2) is required"}"

    if (( ! $+commands[tmux] )); then
        print -u2 "Error: tmux is not installed."
        exit 1
    fi


    _echo_log() {
        local log_file=""
        local log_dir="${HOME}/.oh-my-zsh/custom/plugins/zsh-sergiis-plugin/log"
        if [[ ! -d "${log_dir}" ]]; then
            echo "$*"
            return
        fi

        log_file="${log_dir}/iterm_tmux.log"
        echo "[$(date "+%F %T")][${session_name}:${window_name}] $*" | tee -a "${log_file}"
    }


    # 1. Check if the session exists
    if ! tmux has-session -t "${session_name}" 2>/dev/null; then
        # Session does not exist: Create it, name the first window, and attach in Control Mode
        _echo_log "Creating new session '${session_name}' with window '${window_name}'..."
        if [[ -n "${ITERM_PROFILE:-}" ]]; then
            exec tmux -2 -CC new -s "${session_name}" -n "${window_name}" \; \
                set-option -w @iterm_profile "${ITERM_PROFILE}"
        fi
        exec tmux -2 -CC new -s "${session_name}" -n "${window_name}"
    fi

    # 2. Session exists: check if the desired window (tab) exists.
    local -a windows
    windows=( ${(f)"$(tmux list-windows -t "${session_name}" -F '#{window_name}' 2>/dev/null)"} )
    # shellcheck disable=SC1072,SC1073,SC1009
    if (( ! windows[(I)${window_name}] )); then
        # Create detached (-d) so the active window stays unchanged while iTerm2 creates the native
        # tab for %window-add; then select-window triggers %session-window-changed to focus it.
        # Keep `-CC` on the final exec so iTerm2 treats this launcher tab as a hidden tmux gateway
        # (no "Session Ended" notification).
        _echo_log "Creating new window '${window_name}' in session '${session_name}'..."
        if [[ -n "${ITERM_PROFILE:-}" ]]; then
            tmux new-window -d -t "${session_name}" -n "${window_name}" -c "${PWD}" \
                -e "TMUX_ITERM_PROFILE=${ITERM_PROFILE}"
            tmux set-option -w -t "${session_name}:${window_name}" \
                @iterm_profile "${ITERM_PROFILE}"
        else
            tmux new-window -d -t "${session_name}" -n "${window_name}" -c "${PWD}"
        fi
        if [[ -n $(tmux list-clients -t "${session_name}" 2>/dev/null) ]]; then
            sleep 0.2
            exec tmux -CC select-window -t "${session_name}:${window_name}"
        fi
    fi

    # 3. Session and window exist:
    # Check if an active iTerm2 client is already attached in Control Mode
    if [[ -n $(tmux list-clients -t "${session_name}" 2>/dev/null) ]]; then
        # Client already attached: Select target window
        _echo_log "Switching active tab to '${window_name}' in running session '${session_name}'."
        exec tmux -CC select-window -t "${session_name}:${window_name}"
    fi

    # 4. Session and window exist, but not attached
    _echo_log "Selecting window '${window_name}' before attaching."
    tmux select-window -t "${session_name}:${window_name}"

    # Attach
    _echo_log "Attaching to existing session '${session_name}'..."
    exec tmux -2 -CC attach -t "${session_name}"
}

main "$@"
