# NixOS dotfiles

This repository contains the NixOS and Home Manager configuration for two Linux machines: `laptop` and `desktop`. Both hosts share the same Home Manager setup, so shell, applications, and personal configuration stay consistent across machines while hardware and host-specific services remain separate.

## How it is assembled

`flake.nix` defines the `nixosConfigurations.laptop` and `nixosConfigurations.desktop` outputs. Each output imports its host module and enables Home Manager, which loads the shared `home.nix` for user `ramo`. The host modules then combine their hardware configuration with shared NixOS modules and any host-specific settings.

| Path | Purpose |
| --- | --- |
| `flake.nix` | Flake inputs and the two NixOS system outputs |
| `home.nix` | Shared Home Manager settings, applications, and dotfile links |
| `hosts/laptop/` | Laptop hardware and host-specific NixOS settings |
| `hosts/desktop/` | Desktop hardware and host-specific NixOS settings |
| `imports/` | Shared NixOS and Home Manager modules |
| `config/` | Application configuration, including Doom Emacs, Vim, and htop |
| `local/` | User-managed scripts and other files linked into the home directory |

## What is configured

Shared NixOS modules enable the COSMIC desktop, NetworkManager, Firefox, Steam, and common system tools. They also configure IBus with the Rime engine and enable CUPS printing with the Brother HL-3140CW driver and Avahi discovery.

Shared Home Manager configuration sets up Zsh with completion, suggestions, syntax highlighting, and Powerlevel10k; a Python environment with scientific and notebook packages; and Doom Emacs with language servers and development tools. Rime schema files come from pinned Flake inputs. The repository also links the Doom, Vim, htop, and local script configuration into the home directory.

Host-specific settings currently include:

- **Laptop:** native ACPI backlight handling, System76 scheduling, PipeWire audio, and Lua tools.
- **Desktop:** NVIDIA graphics and driver settings, Steam remote play and server firewall rules, Nix loader libraries, and I²C device access.

## Evaluate and build

Run these commands from the repository root to evaluate or build a host:

```sh
nix eval .#nixosConfigurations.laptop.config.system.build.toplevel.drvPath
nix eval .#nixosConfigurations.desktop.config.system.build.toplevel.drvPath

nixos-rebuild build --flake .#laptop
nixos-rebuild build --flake .#desktop
```

A successful evaluation or build confirms that Nix can evaluate or build the configuration; it does not activate it on a machine. To activate a host configuration, use `sudo nixos-rebuild switch --flake .#laptop` or `sudo nixos-rebuild switch --flake .#desktop` on the corresponding machine.

## Maintenance

Put settings shared by both machines in `home.nix` or an appropriate module under `imports/`. Keep machine-specific settings in the matching `hosts/laptop/` or `hosts/desktop/` module. Do not commit passwords, tokens, private keys, or other secrets to this repository.
