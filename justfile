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

test: test-sandbox

test-sandbox:
  uv run pytest -v sandbox/tests

init: init-ts init-py

init-ts:
  npm install

init-py:
  uv sync

# Reset and reinstall Neovim application state
reinstall-neovim: reset-neovim setup-neovim

# Bootstrap Neovim plugins, tools, and parsers
setup-neovim:
  nvim --headless "+Lazy! restore" +qa
  nvim --headless \
    "+Lazy! load nvim-lspconfig" \
    '+lua require("config.setup")' \
    +qa
  nvim --headless \
    "+Lazy! load nvim-treesitter" \
    '+lua require("nvim-treesitter").install(LazyVim.opts("nvim-treesitter").ensure_installed):wait(300000)' \
    +qa

# Update LazyVim and all Neovim plugins
update-neovim:
  nvim --headless "+Lazy! sync" +qa

# Reset Neovim application state without removing configuration
reset-neovim:
  rm -rf -- \
    "${XDG_DATA_HOME:-$HOME/.local/share}/nvim" \
    "${XDG_STATE_HOME:-$HOME/.local/state}/nvim" \
    "${XDG_CACHE_HOME:-$HOME/.cache}/nvim"

clean:
  sudo nix-collect-garbage -d \
    && nix-collect-garbage -d \
    && sudo nix-store --optimise
