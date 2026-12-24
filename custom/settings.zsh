## Custom Settings
## -------------------------------------------------------------------------------------------------

# shellcheck disable=SC1091
# Custom directory hash.
source "${ZSH_SERGII}/custom/hashdirs.zsh"

# Easy cd to project directories.
cdpath=("${cdpath}" ~d)

# Override oh-my-zsh's default idle terminal title (`%n@%m:%~`) after lib/termsupport.zsh loads,
# since iTerm2 already shows the working directory in the pane title ("Title Components": 5).
# shellcheck disable=SC2034
ZSH_THEME_TERM_TITLE_IDLE="zsh (idle) · %D{%-I:%M%p}"

# Sync iTerm2 profile for panes opened inside a shared tmux -CC session (see bin/iterm_tmux.sh).
# Window option @iterm_profile covers split panes; TMUX_ITERM_PROFILE covers initial pane startup.
# Deferred to a one-shot precmd hook so it runs after Powerlevel10k instant prompt restores stdout
# to the TTY and after iTerm2 attaches %output to the new tab.
if [[ -n "${TMUX:-}" ]]; then
  _apply_iterm_tmux_profile() {
    # Only emit the OSC escape sequence when stdout is an interactive TTY (avoid polluting pipes or
    # redirected subshell output).
    if [[ -t 1 ]]; then
      local profile
      profile="$(tmux show-option -wv -t "${TMUX_PANE}" @iterm_profile 2>/dev/null)" || true
      profile="${profile:-${TMUX_ITERM_PROFILE:-}}"
      if [[ -n "${profile}" ]]; then
        printf '\033]1337;SetProfile=%s\007' "${profile}"
      fi
    fi
    add-zsh-hook -d precmd _apply_iterm_tmux_profile
    unfunction _apply_iterm_tmux_profile
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _apply_iterm_tmux_profile
fi
