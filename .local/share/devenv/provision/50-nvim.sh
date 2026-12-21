#!/bin/bash
# mode: user
set -euxo pipefail
cd

marker="$HOME/.local/state/devenv/50-nvim"
if [[ -f "$marker" ]]; then
    exit 0
fi

export PATH="$PATH:/nix/var/nix/profiles/default/bin:$HOME/.nix-profile/bin"

# init.lua installs the plugins through vim.pack. Treesitter parsers install
# async, so wait for them here or nvim exits before they are built.
nvim --headless \
    -c "lua local ok, err = pcall(function() require('nvim-treesitter').install(vim.g.ts_languages):wait(1800000) end) if not ok then io.stderr:write(tostring(err) .. '\n') vim.cmd('cq') end" \
    -c qa

mkdir -p "$(dirname "$marker")"
touch "$marker"
