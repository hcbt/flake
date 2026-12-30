{
  description = "Nix flake template repository";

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
      forAllSystems =
        function:
        nixpkgs.lib.genAttrs [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ] (system: function nixpkgs.legacyPackages.${system});
    in
    {
      templates.default = {
        path = ./templates/default;
        description = "A generic Nix flake with formatting, development tools, and checks";
        welcomeText = ''
          # Generic Nix flake

          Edit `flake.nix` to add your package, change the supported systems,
          or adjust the development tools and checks.

          Useful commands:
          - `nix develop` - enter the development shell
          - `nix fmt` - format the project
          - `nix flake check` - run the checks
        '';
      };

      formatter = forAllSystems (
        pkgs:
        (treefmt-nix.lib.evalModule pkgs {
          projectRootFile = "flake.nix";
          programs.nixfmt.enable = true;
          programs.prettier.enable = true;
          settings.formatter.prettier.excludes = [
            "flake.lock"
            "templates/default/flake.lock"
          ];
        }).config.build.wrapper
      );

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          nativeBuildInputs = [
            (treefmt-nix.lib.evalModule pkgs {
              projectRootFile = "flake.nix";
              programs.nixfmt.enable = true;
              programs.prettier.enable = true;
              settings.formatter.prettier.excludes = [
                "flake.lock"
                "templates/default/flake.lock"
              ];
            }).config.build.wrapper
          ];
          buildInputs = with pkgs; [
            actionlint
            deadnix
            git
            markdownlint-cli2
            prek
            statix
            typos
            yamllint
          ];
        };
      });

      checks = forAllSystems (pkgs: {
        eval-template = import ./tests/eval-template.nix { inherit pkgs self; };
        eval-starter = import ./tests/eval-starter.nix {
          inherit
            pkgs
            self
            nixpkgs
            treefmt-nix
            git-hooks
            ;
        };
        treefmt =
          (treefmt-nix.lib.evalModule pkgs {
            projectRootFile = "flake.nix";
            programs.nixfmt.enable = true;
            programs.prettier.enable = true;
            settings.formatter.prettier.excludes = [
              "flake.lock"
              "templates/default/flake.lock"
            ];
          }).config.build.check
            self;
        pre-commit = git-hooks.lib.${pkgs.stdenv.hostPlatform.system}.run {
          src = ./.;
          hooks = {
            statix.enable = true;
            deadnix.enable = true;
            actionlint.enable = true;
            yamllint = {
              enable = true;
              settings.preset = "relaxed";
            };
            markdownlint-cli2 = {
              enable = true;
              excludes = [ "^tests/fixtures/" ];
              settings.configuration.config.MD013 = false;
            };
            typos.enable = true;
          };
        };
      });
    };
}
