{
  description = "Markdown preprocessor with Nix support";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      overlay = final: prev: {
        medved = final.writeShellApplication {
          name = "medved";
          runtimeInputs = [ final.python314 ];
          text = ''
            exec python ${./medved.py} "$@"
          '';
        };
      };

      systems = nixpkgs.lib.systems.flakeExposed;
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          let
            pkgs = import nixpkgs {
              inherit system;
              overlays = [ overlay ];
            };
          in
          f pkgs system
        );
    in
    {
      overlays.default = overlay;

      packages = forAllSystems (
        pkgs: system: {
          default = pkgs.medved;
        }
      );

      devShells = forAllSystems (
        pkgs: system: {
          default = pkgs.mkShell {
            packages = [
              pkgs.nixfmt
              pkgs.prek
              pkgs.python314
              pkgs.ruff
              pkgs.ty
              pkgs.uv
            ];

            shellHook = ''
              unset PYTHONPATH
              uv sync --all-extras
              . .venv/bin/activate
            '';
          };
        }
      );

      legacyPackages = forAllSystems (pkgs: system: pkgs);

      nixosConfigurations.example-system = nixpkgs.lib.nixosSystem {
        specialArgs = { };
        system = "x86_64-linux";
        modules = [
          {
            networking.hostName = "example-hostname";
          }
        ];
      };
    };
}
