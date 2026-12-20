# dotfiles

Dotfiles for the host (Void Linux) and for the development VMs. Everything is
installed with `stow .` from the repository root, on the host and in each VM.

## Development VMs

The VMs are created with [Lima](https://lima-vm.io) (qemu, user-mode
networking, automatic port forwarding, no shared disk). The guest is Debian
stable. Tools come from the nix flake in this repository.

### Commands

All commands are `devenv <command>`, run on the host unless noted.

| Command | What it does |
|---|---|
| `devenv bake [limactl args]` | Creates the golden image `devenv-base` from scratch, clones the configured repositories into it, cleans it for cloning and stops it. Deletes the old image first. |
| `devenv new <name> [limactl args]` | Clones `devenv-base` into a new VM and starts it. Fast. |
| `devenv new ops [limactl args]` | Creates the ops VM fresh from the template, never from the image, with the `ops` nix profile. Asks before replacing an existing one. |
| `devenv join [--no-agent] [-d] <name>` | Starts the VM if needed and connects with `kitten ssh`. Forwards the SSH agent and the gpg-agent unless `--no-agent`. |
| `devenv ssh-close <name>` | Closes the shared SSH connection, for example to reconnect with other forwards. |
| `devenv up [+nix]` | Inside a VM. Pulls the dotfiles and upgrades the nix profile to the committed `flake.lock`. `+nix` also updates `flake.lock`; commit and push it afterwards. |

Example: `devenv bake --cpus 8 --memory 16`, then `devenv new work`, then
`devenv join work`.

### Local config

`~/.config/devenv/*.sh` is not versioned (see `.config/devenv/.gitignore`).
It is sourced by the devenv scripts.

```sh
# Cloned into ~/workspace/<repo> of the image by `devenv bake`.
clone_repositories='
git@github.com:org/repo.git
'
```

Cloning needs keys in the host SSH agent (`ssh-add`).

### Files

- `.local/share/devenv/trixie.lima.yaml`: the Lima template.
- `.local/share/devenv/provision/*.sh`: provisioning steps. Lima runs them on
  every boot, so each step keeps a marker file and runs only once.
- `flake.nix`: the `default` profile for development VMs and the `ops` profile,
  which adds awscli2, terraform, terramate and mongodb-atlas-cli.

### Ops VM

Credentials with real access (AWS SSO, EKS, doppler, tailscale) are only used
in the ops VM. Development VMs stay without them, so agents can run freely
there. Rules for the ops VM:

- Do not run claude.
- Do not run code from repositories (`npm install`, `docker run`, `make`).
- Read the diff before applying anything. `terraform plan -out=tfplan`, then
  `terraform apply tfplan`.
- Do not log in to anything in `devenv-base`, because every clone would get
  the login.

## Host requirements

- lima, qemu, jq
- kitty (`kitten ssh`)
- gpg, ssh-agent
- stow, git

## Nvim plugins

Managed with `vim.pack`, versions pinned in `.config/nvim/nvim-pack-lock.json`.
LSPs and formatters come from the nix flake.

- [rose-pine/neovim](https://github.com/rose-pine/neovim) - color theme
- [nvim-lua/plenary.nvim](https://github.com/nvim-lua/plenary.nvim) - dependency of other plugins
- [tpope/vim-sleuth](https://github.com/tpope/vim-sleuth) - detects indentation
- [nvim-mini/mini.surround](https://github.com/nvim-mini/mini.surround) - surround actions
- [nvim-treesitter/nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) - treesitter parsers and highlighting
- [windwp/nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag) - closes HTML/XML tags
- [nvim-treesitter/nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects) - motions on treesitter objects
- [neovim/nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) - LSP configurations
- [stevearc/conform.nvim](https://github.com/stevearc/conform.nvim) - formatting
- [mfussenegger/nvim-lint](https://github.com/mfussenegger/nvim-lint) - linting
- [ibhagwan/fzf-lua](https://github.com/ibhagwan/fzf-lua) - fuzzy search, `vim.ui.select`
- [stevearc/oil.nvim](https://github.com/stevearc/oil.nvim) - file manager as a buffer
- [lewis6991/gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) - git in buffers
- [NeogitOrg/neogit](https://github.com/NeogitOrg/neogit) - git UI
