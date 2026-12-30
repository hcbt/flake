{
  pkgs,
  self,
}:
let
  inherit (pkgs) lib;
  template = self.templates.default;
  files = builtins.attrNames (builtins.readDir template.path);
in
assert lib.assertMsg (self.templates ? default) "the default template must be exported";
assert lib.assertMsg (template.description != "") "the template description must not be empty";
assert lib.assertMsg (template.welcomeText != "") "the template welcome text must not be empty";
assert lib.assertMsg (
  files == [
    ".gitignore"
    "flake.lock"
    "flake.nix"
    "nix"
  ]
) "the template must contain only its starter files";
assert lib.assertMsg (builtins.pathExists (
  template.path + "/nix/package.nix"
)) "the template must ship a package definition";
pkgs.runCommand "eval-template-ok" { } "touch $out"
