help:
  @just --list

rebuild-home: link-configuration-nix stow
  sudo env ADD_NATALIA=1 nixos-rebuild --max-jobs=auto switch

rebuild-work: link-configuration-nix stow
  sudo nixos-rebuild --max-jobs=auto switch

stow:
  stow --no-folding --target="$HOME" home

link-configuration-nix:
  sudo ln -sfnT \
    "$(realpath ./etc/nixos/configuration.nix)" \
    /etc/nixos/configuration.nix

clean:
  sudo nix-collect-garbage -d \
    && nix-collect-garbage -d \
    && sudo nix-store --optimise
