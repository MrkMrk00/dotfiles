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
              mongosh
              terramate
              apify-cli

              # LSPs
              stylua
              oxfmt
              oxlint
              tsgolint
              typescript-language-server
              python315
              python315Packages.jedi-language-server
              python315Packages.mypy
              python315Packages.flake8
              python315Packages.pip
              python315Packages.cfn-lint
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
