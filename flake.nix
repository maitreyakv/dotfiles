{
  description = "Maitreya's dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;
        overlays = import ./nix/overlays;
      };

      mkSystem = specialArgs: nixpkgs.lib.nixosSystem {
        inherit system specialArgs;

        modules = [
          ./etc/nixos/configuration.nix
        ];
      };
    in
    {
      nixosConfigurations = {
        home = mkSystem {
          addNatalia = true;
          rtx3070 = true;
        };

        work = mkSystem {
          addNatalia = false;
          rtx3070 = false;
        };
      };

      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = import ./nix/tools.nix {
          inherit pkgs;
        };
      };
    };
}
