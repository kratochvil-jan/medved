# Medved

This file is parsed as part of the python tests.
Reader should open this in raw mode to see the comments

## Output modes

### Run python code, format output as code

<!-- run code text
python
print("hello")
print("world")
-->

```text
hello
world
```

<!-- END -->

### Run bash commands, format output as list

<!-- run list
bash
echo line1
echo line2
-->

- line1
- line2

<!-- END -->

### Output format as plain text (no auto formatting)

<!-- run text
bash
echo "- [ ] Open task"
echo "- [x] Done"
-->

- [ ] Open task
- [x] Done

<!-- END -->

## Stdlib with Nix

Medved has built-in support for handling Nix expressions and flakes.

Use `python-stdlib` as the command runner.

This exposes the user script to these additional functions

### nix_eval

Evaluate a user `nix` expression.
The user can use `pkgs` from `<nixpkgs>` and `lib` in their expression.

The expression is evaluated as `--impure` importing of other `nix` files relative to the local directory.

<!-- run code text
python-stdlib
print(nix_eval("1+1"))
-->

```text
2
```

<!-- END -->
                                                                  k
### nix_eval_flake

Evaluate a nix flake output.

Expects:

- `flake_output` - name of the flake output - must begin with `.#`
- `expr` - expression that is applied over the flake output

The user can use `pkgs` from `<nixpkgs>` and `lib` in their expression.
** This does not run as `--impure` so you can't use **

Examples:

<!-- run code text
python-stdlib
print(
  nix_eval_flake(".#devShells.x86_64-linux", "flakeOutput.default.name")
)
-->

```text
nix-shell
```

<!-- END -->

<!-- run code text
python-stdlib
print(
  nix_eval_flake(".#nixosConfigurations.example-system", "flakeOutput.config.networking.hostName")
)
-->

```text
example-hostname
```

<!-- END -->

### Stdlib examples

#### `nix_eval`

Examples to parse a nix file <./users.nix>.
Contents of the file:
<!-- run code nix
bash
cat ./users.nix
-->

```nix
{ lib, ... }:

let
  users = {
    bob = { };
    alice = { };
    root = { };
  };
in
{
  users.users = {
    "root" = { };
  }
  // lib.mapAttrs
    (
      name: user:
        user
    )
    users;
}
```

<!-- END -->

Eval a basic `nix` expression

<!-- run code
python-stdlib
print(
  nix_eval("1+1")
)
-->

```None
2
```

<!-- END -->

Import a nix file and transform the result

<!-- run list
python-stdlib
expr = """\
let
  imported-users = (import ./users.nix) { inherit lib; };
in
  builtins.concatStringsSep "\n" (builtins.attrNames imported-users.users.users)
"""
print(
  nix_eval(expr)
)
-->

- alice
- bob
- root

<!-- END -->

Use `lib`

<!-- run code
python-stdlib
expr = """\
let
  imported-users = (import ./users.nix) { inherit lib; };
in
  lib.concatStringsSep "\n" (lib.attrNames imported-users.users.users)
"""
print(
  nix_eval(expr)
)
-->

```None
alice
bob
root
```

<!-- END -->

#### `nix_eval_flake`

Evaluate multiple times

<!-- run list
python-stdlib
print(nix_eval_flake(".#legacyPackages.x86_64-linux", "flakeOutput.hello.pname"))
print(nix_eval_flake(".#legacyPackages.x86_64-linux", "flakeOutput.hello.version"))
print(nix_eval_flake(".#legacyPackages.x86_64-linux", "flakeOutput.hello"))
-->

- hello
- 2.12.3
- /nix/store/5z2yp3ysx8476c8g5w25b0smlgkjvaq3-hello-2.12.3

<!-- END -->

Or combine in one nix expression for faster evaluation

<!-- run list
python-stdlib
expr = """\
let
  package = flakeOutput.hello;
in
  builtins.concatStringsSep "\n" [ package.pname package.version package ]
"""
print(
  nix_eval_flake(".#legacyPackages.x86_64-linux", expr)
)
-->

- hello
- 2.12.3
- /nix/store/5z2yp3ysx8476c8g5w25b0smlgkjvaq3-hello-2.12.3

<!-- END -->
