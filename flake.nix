{
  description = "Dev VM tool profile";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs, ... }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        {
          default = pkgs.buildEnv {
            name = "global-devenv-tools";
            paths = with pkgs; [
              neovim
              claude-code
              fzf
              ripgrep
              zoxide
              tree-sitter
              fnm
              awscli2
              kubectl
              kustomize
              kubernetes-helm
              helmfile
              k3d
              doppler
              gh
              jq
              yq
              terramate
              apify-cli
              sofka
              mongodb-atlas-cli

              # LSPs
              stylua
              oxfmt
              oxlint
              tsgolint
              typescript-language-server
              python314
              python314Packages.jedi-language-server
              python314Packages.mypy
              python314Packages.flake8
              python314Packages.pip
              python314Packages.cfn-lint
              go
              gopls
              golangci-lint
              golangci-lint-langserver
            ];
          };
        }
      );
    };
}
