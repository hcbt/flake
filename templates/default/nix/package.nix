# Replace this with your project's package. Keeping it behind `callPackage`
# means `nix build`, `nix run`, and the dev shell all use the same derivation.
{ writeShellApplication }:
writeShellApplication {
  name = "hello-flake";
  text = ''
    echo "hello from $(basename "$0")"
  '';
  meta = {
    description = "Placeholder program for this flake template";
    mainProgram = "hello-flake";
  };
}
