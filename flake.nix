{
  description = "Maitreya's dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;

        overlays = [
          (import ./nix/overlays/pulumi.nix)
          (import ./nix/overlays/pulumi-python.nix)
        ];
      };
    in
    {
      nixosConfigurations = {
        home = nixpkgs.lib.nixosSystem {
          inherit system;

          specialArgs = {
            addNatalia = true;
            rtx3070 = true;
          };

          modules = [
            ./etc/nixos/configuration.nix
          ];
        };

        work = nixpkgs.lib.nixosSystem {
          inherit system;

          specialArgs = {
            addNatalia = false;
            rtx3070 = false;
          };

          modules = [
            ./etc/nixos/configuration.nix
          ];
        };
      };

      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = import ./nix/tools.nix {
          inherit pkgs;
        };
      };
    };
}
