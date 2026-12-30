# Nix flake template

A template repository for a generic Nix flake with formatting, a development
shell, git hooks, checks, and a package. It uses `nixpkgs-unstable`,
`treefmt-nix`, and `git-hooks.nix`, with outputs for `x86_64-linux`,
`aarch64-linux`, and `aarch64-darwin`.

The canonical starter is
[`templates/default/flake.nix`](templates/default/flake.nix). The root
`flake.nix` imports that file and runs it against this repository's own root,
so the template cannot drift from what is tested here.

## Create a clean project with Nix

Run this in an empty directory:

```sh
nix flake init -t github:hcbt/flake
```

This copies only the files in `templates/default/`; it does not copy this
repository's CI, Dependabot configuration, or template registry. The default
template is named `default`, so the `#default` suffix is optional.

Then enter the shell and run the checks:

```sh
nix develop
nix flake check
```

The starter includes a lockfile for reproducible checks; run `nix flake update`
when you want to refresh its inputs.

## What the starter gives you

| Command           | Effect                                              |
| ----------------- | --------------------------------------------------- |
| `nix develop`     | Shell with the tools, and installs the git hooks    |
| `nix build`       | Builds `packages.default`                           |
| `nix run`         | Runs `apps.default`                                 |
| `nix fmt`         | Formats with the same treefmt config the checks use |
| `nix flake check` | Builds the package, the dev shells, and every check |

`nix develop` runs the `shellHook` from `git-hooks.nix`, which links
`.pre-commit-config.yaml` into the repository and installs the hooks into
`.git/hooks`. The tool list comes from the hooks themselves through
`enabledPackages`, so a hook cannot be declared without its tool being present.

The hooks run treefmt, `statix`, `deadnix`, `actionlint`, `yamllint`,
`markdownlint-cli2`, and `typos`. `checks.treefmt` and `checks.pre-commit` run
the same two things in CI, so local and CI behaviour match.

## Customize the starter

In a generated project, edit `flake.nix` to:

- Change the description and supported systems (the `systems` list).
- Add formatters to the single `treefmtFor` definition; `nix fmt`, the
  `treefmt` hook, and `checks.treefmt` all pick it up.
- Add hooks to the single `hooksFor` definition; the dev shell and
  `checks.pre-commit` both pick them up.
- Add packages, apps, or other outputs for your project.

Replace `nix/package.nix`. It is wired through `callPackage`, so the dev shell,
`nix build`, and `nix run` all use the same derivation. Delete the `packages`
and `apps` outputs if the repository only needs a shell.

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

## Maintain this template repository

```sh
nix flake check
nix flake check --all-systems --no-build
```

The root flake calls the starter's `outputs` with its own `self`, and the
starter runs its hooks and checks against `self.outPath`. A generated project
therefore checks its own files, and this repository checks its own files, with
no per-repository configuration to keep in sync.

Beyond the starter's `treefmt` and `pre-commit` checks, this repository adds
`eval-template` (the template ships exactly its starter files) and
`eval-starter` (the starter provides the documented outputs for every
supported system).

CI runs on `ubuntu-latest` and `macos-latest`, so both Linux and Darwin outputs
are actually built, not only evaluated. It also checks `templates/default/` as
an independent flake, installs the template into a temporary directory, and
builds and runs the result. Dependabot updates the root and starter lockfiles
weekly, along with GitHub Actions.

## License

MIT; see [LICENSE](LICENSE).
