#!/bin/bash
# mode: system
set -euxo pipefail

marker=/var/lib/devenv/15-tailscale
if [[ -f "$marker" ]]; then
    exit 0
fi

export DEBIAN_FRONTEND=noninteractive

# Pinned key hash, so a changed key on the server fails the install instead of being trusted.
# Key 2596A99EAAB33821893C0A79458CA832957F5868 (Tailscale package signing key).
key_sha256='3e03dacf222698c60b8e2f990b809ca1b3e104de127767864284e6c228f1fb39'
keyring=/usr/share/keyrings/tailscale-archive-keyring.gpg
codename=$(. /etc/os-release && echo "$VERSION_CODENAME")

curl -fsSL "https://pkgs.tailscale.com/stable/debian/$codename.noarmor.gpg" -o "$keyring.tmp"
echo "$key_sha256  $keyring.tmp" | sha256sum --check --strict
mv "$keyring.tmp" "$keyring"
chmod 0644 "$keyring"

tee /etc/apt/sources.list.d/tailscale.list <<SOURCES
deb [signed-by=$keyring] https://pkgs.tailscale.com/stable/debian $codename main
SOURCES

apt-get update
apt-get install --no-install-recommends -y tailscale

# Login stays manual (tailscale up), so no auth key is stored in the image.
systemctl enable --now tailscaled

mkdir -p "$(dirname "$marker")"
touch "$marker"
