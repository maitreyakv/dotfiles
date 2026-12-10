# dotfiles

My personal dotfiles and NixOS configurations, managed using Nix flakes and GNU Stow.

## Requirements

- [Nix](https://nixos.org/download/) package manager
- `nix-command` and `flakes` experimental features enabled

## Setup

Clone the repository into `~/dotfiles`:

```bash
nix shell nixpkgs#git --command git clone https://github.com/maitreyakv/dotfiles ~/dotfiles
cd ~/dotfiles
```

Enter a temporary shell containing Just and GNU Stow:

```bash
nix shell --inputs-from . nixpkgs#just nixpkgs#stow
```

Install the application configuration files:

```bash
just stow
```

## Usage

### Ephemeral shell

The flake provides a development shell containing the tools listed in [`nix/tools.nix`](nix/tools.nix).

```bash
nix develop --command zsh
```

The tools are available for the duration of the shell session.

### NixOS

The flake provides two NixOS configurations:

- `home`: Home machine with NVIDIA drivers, Ollama, and additional user configuration.
- `work`: Work machine with the standard configuration.

The hardware configuration is managed locally by each machine and must be present at `/etc/nixos/hardware-configuration.nix`.

Install or rebuild the appropriate configuration:

```bash
just rebuild-home
```

or:

```bash
just rebuild-work
```

Reboot if necessary.

### Updates

All flake dependencies are pinned in `flake.lock`.

Update dependencies:

```bash
just update
```

Review the changes:

```bash
git diff flake.lock
```

Rebuild the appropriate NixOS configuration to apply the updates.

Commit the updated lock file to share the same dependency revisions across machines.

### Maintenance

List available commands:

```bash
just --list
```

Run checks:

```bash
just check
```

Remove old generations, collect garbage, and optimize the Nix store:

```bash
just clean
```
