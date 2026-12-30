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
    inputs@{
      self,
      nixpkgs,
      treefmt-nix,
      git-hooks,
      ...
    }:
    let
      # The starter is the single definition of the formatter, hooks, dev
      # shell, package, and checks. This repository runs the same code with its
      # own `self`, so the template cannot drift from what is tested here.
      starter = import ./templates/default/flake.nix;
      starterOutputs = starter.outputs inputs;
    in
    starterOutputs
    // {
      templates.default = {
        path = ./templates/default;
        description = "A generic Nix flake with formatting, development tools, and checks";
        welcomeText = ''
          # Generic Nix flake

          A placeholder program lives in `nix/package.nix`; replace it with
          your project's package. `flake.nix` holds the development tools,
          hooks, and checks.

          Useful commands:
          - `nix develop` - enter the development shell and install the hooks
          - `nix build` - build the package
          - `nix run` - run the package
          - `nix fmt` - format the project
          - `nix flake check` - run the checks
        '';
      };

      checks = nixpkgs.lib.mapAttrs (
        system: checks:
        checks
        // {
          eval-template = import ./tests/eval-template.nix {
            pkgs = nixpkgs.legacyPackages.${system};
            inherit self;
          };
          eval-starter = import ./tests/eval-starter.nix {
            pkgs = nixpkgs.legacyPackages.${system};
            inherit
              self
              nixpkgs
              treefmt-nix
              git-hooks
              ;
          };
        }
      ) starterOutputs.checks;
    };
}
