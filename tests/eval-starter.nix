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
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];
  outputs = starter.outputs {
    inherit
      self
      nixpkgs
      treefmt-nix
      git-hooks
      ;
  };
in
assert lib.assertMsg (builtins.isAttrs starter.inputs) "starter inputs must be an attribute set";
assert lib.assertMsg (builtins.isFunction starter.outputs) "starter outputs must be a function";
assert lib.assertMsg (lib.all (
  system: builtins.hasAttr system outputs.formatter
) systems) "the starter must provide a formatter for every supported system";
assert lib.assertMsg (lib.all (
  system: builtins.hasAttr system outputs.devShells
) systems) "the starter must provide dev shells for every supported system";
assert lib.assertMsg (lib.all (
  system: builtins.hasAttr "default" outputs.devShells.${system}
) systems) "the starter must provide a default dev shell for every supported system";
assert lib.assertMsg (lib.all (
  system: builtins.hasAttr system outputs.checks
) systems) "the starter must provide checks for every supported system";
assert lib.assertMsg (lib.all (
  system:
  builtins.attrNames outputs.checks.${system} == [
    "pre-commit"
    "treefmt"
  ]
) systems) "the starter must provide treefmt and pre-commit checks for every supported system";
pkgs.runCommand "eval-starter-ok" { } "touch $out"
