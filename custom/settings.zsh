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
