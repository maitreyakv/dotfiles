{
  description = "Maitreya's dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs }: {
    nixosConfigurations = {
      home = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        specialArgs = {
          addNatalia = true;
          rtx3070 = true;
        };

        modules = [
          ./etc/nixos/configuration.nix
        ];
      };

      work = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        specialArgs = {
          addNatalia = false;
          rtx3070 = false;
        };

        modules = [
          ./etc/nixos/configuration.nix
        ];
      };
    };
  };
}
