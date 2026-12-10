help:
  @just --list

rebuild-home: stow
  sudo nixos-rebuild --max-jobs=auto switch --flake .#home --impure

rebuild-work: stow
  sudo nixos-rebuild --max-jobs=auto switch --flake .#work --impure

update:
  nix flake update

stow:
  stow --no-folding --target="$HOME" home

check: check-ts

check-ts:
  npx --no-install tsc --noEmit

clean:
  sudo nix-collect-garbage -d \
    && nix-collect-garbage -d \
    && sudo nix-store --optimise
