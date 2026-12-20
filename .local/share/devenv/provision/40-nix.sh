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
    sudo mkdir -p /etc/nix
    echo 'experimental-features = nix-command flakes' | sudo tee /etc/nix/nix.conf
fi

. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

sudo loginctl enable-linger "$(whoami)"
nix profile add ~/dotfiles#default

mkdir -p "$(dirname "$marker")"
touch "$marker"
