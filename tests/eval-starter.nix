{
  pkgs,
  self,
  nixpkgs,
  treefmt-nix,
  git-hooks,
}:
let
  inherit (pkgs) lib;
  starter = import ../templates/default/flake.nix;

  # Deliberately a literal: this is the contract the starter must satisfy. It
  # matches the one system list in `templates/default/flake.nix`.
  expectedSystems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];

  expectedChecks = [
    "pre-commit"
    "treefmt"
  ];

  outputs = starter.outputs {
    inherit
      self
      nixpkgs
      treefmt-nix
      git-hooks
      ;
  };

  eachSystem = f: lib.all f expectedSystems;
in
assert lib.assertMsg (builtins.isAttrs starter.inputs) "starter inputs must be an attribute set";
assert lib.assertMsg (builtins.isFunction starter.outputs) "starter outputs must be a function";
assert lib.assertMsg (
  builtins.attrNames outputs.devShells == lib.sort (a: b: a < b) expectedSystems
) "the starter must support exactly the documented systems";
assert lib.assertMsg (eachSystem (
  system: builtins.hasAttr system outputs.formatter
)) "the starter must provide a formatter for every supported system";
assert lib.assertMsg (eachSystem (
  system: builtins.hasAttr "default" outputs.devShells.${system}
)) "the starter must provide a default dev shell for every supported system";
assert lib.assertMsg (eachSystem (
  system: builtins.hasAttr "default" outputs.packages.${system}
)) "the starter must provide a default package for every supported system";
assert lib.assertMsg (eachSystem (
  system: outputs.apps.${system}.default.type == "app"
)) "the starter must provide a default app for every supported system";
assert lib.assertMsg (eachSystem (
  system: builtins.attrNames outputs.checks.${system} == expectedChecks
)) "the starter must provide treefmt and pre-commit checks for every supported system";
pkgs.runCommand "eval-starter-ok" { } "touch $out"
