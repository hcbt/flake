# Nix flake template

A template repository for a generic Nix flake with formatting, development
tools, and checks. It uses `nixpkgs-unstable`, `treefmt-nix`, and
`git-hooks.nix`, with outputs for `x86_64-linux`, `aarch64-linux`, and
`aarch64-darwin`.

The canonical starter is
[`templates/default/flake.nix`](templates/default/flake.nix). The root
`flake.nix` exposes that directory as `templates.default` and defines the
repository's formatter, development shell, and evaluation, formatting, and
lint checks in the style of `agents-nix`.

## Create a clean project with Nix

Run this in an empty directory:

```sh
nix flake init -t github:hcbt/flake
```

This copies only the files in `templates/default/`; it does not copy this
repository's CI, Dependabot configuration, or template registry. The default
template is named `default`, so the `#default` suffix is optional.

Then run the checks without entering an interactive shell:

```sh
nix develop -c nix flake check
```

Enter the shell with `nix develop`. Use `nix fmt` to format the project. The
starter includes a lockfile for reproducible checks; run `nix flake update`
when you want to refresh its inputs.

## Use GitHub's template button

GitHub's **Use this template** button copies the entire repository, including
`.github/`, this README, and `templates/`. GitHub cannot select only
`templates/default/` for the copy.

Therefore, use the Nix command above when you want a clean standalone starter.
A GitHub copy is a copy of the whole template repository, including its
maintenance files and repository-level checks. The root flake is for
maintaining the template repository; use the nested starter for a clean
project. If you want the GitHub button itself to produce a clean standalone
project, the root flake must instead be the standalone starter, or the two
distribution methods must use separate repositories.

## Customize the starter

In a generated project, edit `flake.nix` to:

- Change the description and supported systems.
- Add `packages`, `apps`, or other outputs for your project.
- Adjust `devShells.default` and its `buildInputs`.
- Enable or configure the formatting and Git hook checks.

The starter's checks include `treefmt`, `statix`, `deadnix`, `actionlint`,
`yamllint`, `markdownlint-cli2`, and `typos`.

## Maintain this template repository

Run the repository checks and evaluate every supported system:

```sh
nix flake check
nix flake check --all-systems --no-build
```

The repository checks include `eval-template` and `eval-starter`, alongside
`treefmt` and the pre-commit hooks. CI also checks `templates/default/` as an
independent flake and tests installing the default Nix template. Dependabot
updates the root and starter lockfiles weekly, along with GitHub Actions.

## License

MIT; see [LICENSE](LICENSE).
