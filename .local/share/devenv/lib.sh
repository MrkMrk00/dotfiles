# Sourced by the devenv scripts.

DEVENV_CONFIG_DIR="$HOME/.config/devenv"

# Prints one variable set by ~/.config/devenv/*.sh. Sourced in a subshell, so a
# config cannot change variables of the calling script.
function devenv_config() {
    local __devenv_var="$1"

    (
        for config in "$DEVENV_CONFIG_DIR"/*.sh; do
            if [[ -f "$config" ]]; then
                . "$config"
            fi
        done

        printf '%s\n' "${!__devenv_var:-}"
    )
}
