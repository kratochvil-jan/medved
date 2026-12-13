{
  description = "Medved";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      forAllSystems = lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        rec
        {
          medved = pkgs.writeShellApplication {
            name = "medved";
            runtimeInputs = [ pkgs.python314 ];
            text = ''
              exec python ${./medved.py} "$@"
            '';
          };
          default = medved;
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.python314
              pkgs.uv
              pkgs.ruff
              pkgs.ty
              pkgs.prek
            ];

            shellHook = ''
              unset PYTHONPATH
              uv sync --all-extras
              . .venv/bin/activate
            '';
          };
        }
      );

      legacyPackages = forAllSystems
        (
          system:
          let pkgs = nixpkgs.legacyPackages.${system};
          in pkgs
        );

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
