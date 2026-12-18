{
  description = "sindrip's dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # No `follows` on purpose: overriding the overlay's nixpkgs would change
    # the derivation hash and miss its binary cache, forcing source builds.
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    # mise >= 2026.12.2 for TLS 1.3 on macOS (jdx/mise#16409), from the unmerged
    # NixOS/nixpkgs#599762. Drop for plain `mise` once nixpkgs-unstable has it.
    nixpkgs-mise.url = "github:NixOS/nixpkgs/f9694d36a0b4621399c7e37671e58b5c9e30a6f5";
    # tpm and tmux plugins, pinned here instead of cloned by tpm at runtime.
    # Inputs are a flat namespace (their second level is the input-spec
    # schema: url/flake/follows/...), so the grouping is in the name only.
    "tmux.tpm" = {
      url = "github:tmux-plugins/tpm";
      flake = false;
    };
    "tmux.catppuccin" = {
      url = "github:catppuccin/tmux";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      neovim-nightly-overlay,
      ...
    }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "copilot-language-server";
          };
          zsh-plugins = pkgs.buildEnv {
            name = "zsh-plugins";
            paths = [
              pkgs.zsh-autosuggestions
              pkgs.zsh-fast-syntax-highlighting
              pkgs.zsh-history-substring-search
            ];
            pathsToLink = [ "/share/zsh/plugins" ];
          };
          # dir names must match the repo basename of the @plugin lines in
          # tmux.conf: that is how tpm looks plugins up
          tmux-plugins = pkgs.buildEnv {
            name = "tmux-plugins";
            paths = [
              (pkgs.tmuxPlugins.mkTmuxPlugin {
                pluginName = "tpm";
                rtpFilePath = "tpm";
                version = inputs."tmux.tpm".shortRev;
                src = inputs."tmux.tpm";
              })
              (pkgs.tmuxPlugins.mkTmuxPlugin {
                pluginName = "tmux"; # catppuccin/tmux
                rtpFilePath = "catppuccin.tmux";
                version = inputs."tmux.catppuccin".shortRev;
                src = inputs."tmux.catppuccin";
              })
            ];
          };
        in
        rec {
          neovim = neovim-nightly-overlay.packages.${system}.default;
          pi = pkgs.pi-coding-agent;
          default = neovim;

          zsh = pkgs.symlinkJoin {
            name = "zsh";
            paths = [ pkgs.zsh ];
            nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
            postBuild = ''
              wrapProgram $out/bin/zsh \
                --inherit-argv0 \
                --set ZSH_PLUGIN_DIR ${zsh-plugins}/share/zsh/plugins
            '';
            meta.mainProgram = "zsh";
          };

          # tmux wrapped so tpm finds itself and the pinned plugins, and so
          # new panes run the packaged zsh (tmux default-shell = $SHELL)
          tmux = pkgs.symlinkJoin {
            name = "tmux";
            paths = [ pkgs.tmux ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/tmux \
                --set TMUX_PLUGIN_MANAGER_PATH ${tmux-plugins}/share/tmux-plugins \
                --set SHELL ${zsh}/bin/zsh
            '';
          };

          tools = pkgs.buildEnv {
            name = "cli-tools";
            paths = with pkgs; [
              # Shell and terminal tools
              direnv
              nix-direnv
              sesh
              herdr
              starship
              zoxide
              zsh # Wrapped package defined above.

              # CLI utilities
              bat
              eza
              fd
              fzf
              go-task
              jq
              yq
              obscura
              ripgrep
              xdg-ninja

              # Git
              difftastic
              gh
              lazygit

              pi-coding-agent

              # Editor tools
              biome
              clang-tools
              copilot-language-server
              gopls
              lua-language-server
              nixfmt
              prettier
              shfmt
              stylua
              tree-sitter
              typescript

              # Language runtimes and toolchains
              bun
              go_1_27

              # Toolchain and package managers
              # Tests off: some need /bin/ps, which is setuid and so can't run in
              # darwin Nix builds.
              (inputs.nixpkgs-mise.legacyPackages.${system}.mise.overrideAttrs { doCheck = false; })
              # Newer client for relative-worktree support; daemon stays system-managed.
              nixVersions.latest
              rustup

              # Python tools
              ruff
              ty
              uv

              # Cloud and containers
              (google-cloud-sdk.withExtraComponents [
                google-cloud-sdk.components.gke-gcloud-auth-plugin
              ])
              lazydocker
              docker-compose
              openbao
              opentofu

              # Kubernetes tools
              crossplane-cli
              flux9s
              fluxcd
              fluxcd-operator
              k9s
              kubectl
              kubectx
              kubernetes-helm
            ];
          };
        }
      );
    };
}
