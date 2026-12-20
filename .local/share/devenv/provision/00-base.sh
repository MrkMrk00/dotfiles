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

# Done here instead of with Lima's upgradePackages, which can run again when a
# clone boots. The marker keeps it to the first boot of a fresh VM.
apt-get dist-upgrade -y -o Dpkg::Options::=--force-confold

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

# Lets the forwarded gpg socket replace a stale socket file instead of failing
# the forward. Client-side StreamLocalBindUnlink only covers local forwards.
# DEVENV_SECRETS carries the secrets from devenv-join, see .bashrc.
tee /etc/ssh/sshd_config.d/devenv.conf <<'SSHD'
StreamLocalBindUnlink yes
AcceptEnv DEVENV_SECRETS
SSHD
systemctl reload ssh

mkdir -p "$(dirname "$marker")"
touch "$marker"
