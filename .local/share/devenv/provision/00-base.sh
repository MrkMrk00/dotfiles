#!/bin/bash
# mode: system
set -euxo pipefail

# Lima runs provision scripts on every boot. The marker makes this step run once.
marker=/var/lib/devenv/00-base
if [[ -f "$marker" ]]; then
    exit 0
fi

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install --no-install-recommends -y \
    git stow curl vim ca-certificates sudo xz-utils unzip build-essential \
    gnupg gpg-agent

# The host gpg-agent is forwarded over SSH, so the local sockets must not exist.
systemctl --global mask    \
    gpg-agent.socket         \
    gpg-agent-extra.socket   \
    gpg-agent-browser.socket \
    gpg-agent-ssh.socket     \
    gpg-agent.service

mkdir -p "$(dirname "$marker")"
touch "$marker"
