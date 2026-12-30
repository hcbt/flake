{
  description = "A generic Nix flake with formatting, development tools, and checks";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
      git-hooks,
      ...
    }:
    let
      # The source the hooks and checks run against. `self.outPath` is the
      # flake's own tree, so a generated project checks its own files and this
      # repository checks its own files.
      src = self.outPath;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      treefmtFor =
        pkgs:
        (treefmt-nix.lib.evalModule pkgs {
          projectRootFile = "flake.nix";
          programs.nixfmt.enable = true;
          programs.prettier.enable = true;
        }).config.build;

      hooksFor =
        pkgs:
        git-hooks.lib.${pkgs.stdenv.hostPlatform.system}.run {
          inherit src;
          hooks = {
            treefmt = {
              enable = true;
              packageOverrides.treefmt = (treefmtFor pkgs).wrapper;
            };
            statix.enable = true;
            deadnix.enable = true;
            actionlint.enable = true;
            yamllint = {
              enable = true;
              settings.preset = "relaxed";
            };
            markdownlint-cli2.enable = true;
            typos.enable = true;
          };
        };

      packagesFor = pkgs: {
        default = pkgs.callPackage ./nix/package.nix { };
      };
    in
    {
      formatter = forAllSystems (pkgs: (treefmtFor pkgs).wrapper);

      packages = forAllSystems packagesFor;

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = nixpkgs.lib.getExe (packagesFor pkgs).default;
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          # Installs the hooks below into .git/hooks on `nix develop`, so the
          # same hooks run locally and in `nix flake check`.
          inherit (hooksFor pkgs) shellHook;
          packages = [
            pkgs.git
            (treefmtFor pkgs).wrapper
          ]
          ++ (hooksFor pkgs).enabledPackages;
        };
      });

      checks = forAllSystems (pkgs: {
        treefmt = (treefmtFor pkgs).check self;
        pre-commit = hooksFor pkgs;
      });
    };
}
