#!/bin/bash
# mode: user
set -euxo pipefail
cd

marker="$HOME/.local/state/devenv/40-nix"
if [[ -f "$marker" ]]; then
    exit 0
fi

if ! [[ -d /nix ]]; then
    sh <(curl -L https://nixos.org/nix/install) --daemon --yes

    # Append, because the installer already wrote build-users-group into this file.
    # The larger buffer and job counts keep downloads from stalling on unpacking.
    sudo tee -a /etc/nix/nix.conf <<'CONF'
experimental-features = nix-command flakes
download-buffer-size = 268435456
max-substitution-jobs = 32
http-connections = 50
max-jobs = auto
CONF
    sudo systemctl restart nix-daemon
fi

. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

sudo loginctl enable-linger "$(whoami)"
# Lima passes param.Profile from the yaml as PARAM_Profile.
nix profile add "$HOME/dotfiles#${PARAM_Profile:-default}"

mkdir -p "$(dirname "$marker")"
touch "$marker"
