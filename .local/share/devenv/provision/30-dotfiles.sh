#!/bin/bash
# mode: user
set -euxo pipefail
cd

marker="$HOME/.local/state/devenv/30-dotfiles"
if [[ -f "$marker" ]]; then
    exit 0
fi

mkdir -p ~/.local/{share,state} ~/.config ~/.ssh

if ! [[ -d ~/dotfiles ]]; then
    # HTTPS for the clone because no SSH agent is forwarded during provisioning.
    git clone --depth=1 https://github.com/MrkMrk00/dotfiles ~/dotfiles
    git -C ~/dotfiles remote set-url origin git@github.com:MrkMrk00/dotfiles.git
fi

rm -f ~/.zshrc ~/.bashrc
stow -d ~/dotfiles -t ~ .

if ! [[ -f ~/.ssh/known_hosts ]]; then
    ssh-keyscan github.com > ~/.ssh/known_hosts
fi

mkdir -p "$(dirname "$marker")"
touch "$marker"
