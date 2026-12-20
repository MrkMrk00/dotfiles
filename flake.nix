{
  description = "Dev VM tool profile";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.xz";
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

          opsTools = with pkgs; [
            awscli2
            terraform
            terramate
            mongodb-atlas-cli
            sofka
          ];

          sharedTools = with pkgs; [
            neovim
            claude-code
            fzf
            ripgrep
            zoxide
            tree-sitter
            fnm
            kubectl
            kustomize
            kubernetes-helm
            helmfile
            k3d
            gh
            jq
            yq
            apify-cli
            doppler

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
        in
        {
          default = pkgs.buildEnv {
            name = "global-devenv-tools";
            paths = sharedTools;
          };

          ops = pkgs.buildEnv {
            name = "global-devenv-tools-ops";
            paths = sharedTools ++ opsTools;
          };
        }
      );
    };
}
