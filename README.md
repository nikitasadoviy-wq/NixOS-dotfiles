# NixOS Dotfiles

<p align="center">
  <img src="https://img.shields.io/badge/NixOS-Unstable-5277C3?style=for-the-badge&logo=nixos&logoColor=white" alt="NixOS Unstable" />
  <img src="https://img.shields.io/badge/Home--Manager-enabled-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white" alt="Home Manager" />
  <img src="https://img.shields.io/badge/Theme-Gruvbox-d79921?style=for-the-badge" alt="Gruvbox theme" />
  <img src="https://img.shields.io/badge/Theme-Catppuccin-cba6f7?style=for-the-badge" alt="Catppuccin theme" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-f5a97f?style=for-the-badge&logo=opensourceinitiative&logoColor=white" alt="MIT License" /></a>
</p>

A modular NixOS configuration built around **Hyprland**, **Home Manager** and **Nix Flakes**.

This repository is a personal fork of [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS), adapted with additional theming and configuration changes. It is still a work in progress.

## Features

- Nix Flakes with an unstable Nixpkgs channel
- Home Manager integration
- Hyprland desktop configuration
- Multiple desktop environments and window managers available in modules
- Waybar and Rofi configuration
- Gruvbox and Catppuccin theme options
- Zen Browser configuration
- NVIDIA, AMD and Intel graphics module options
- Modular host-specific settings
- Development shell templates
- GitHub Actions checks for Nix syntax, shell syntax, flake metadata and host evaluation

## Repository layout

```text
.
├── .github/workflows/  # CI workflows
├── dev-shells/         # Development shell templates
├── hosts/              # Host-specific NixOS configurations
├── modules/            # Reusable NixOS and Home Manager modules
├── overlays/           # Nixpkgs overlays
├── pkgs/               # Custom packages
├── flake.nix
├── flake.lock
├── install.sh
└── live-install.sh
```

## Available hosts

The flake currently exports these NixOS configurations:

| Host | Description |
| --- | --- |
| `Default` | General-purpose host configuration |
| `Singularity` | Alternative host configuration |

Both tracked host configurations currently target `x86_64-linux`.

## Themes

Theme selection is configured per host in `hosts/<Host>/variables.nix`:

```nix
theme = "gruvbox"; # gruvbox or catppuccin
```

Not every desktop component necessarily supports dynamic theme switching yet.

## Getting started

1. Install NixOS with Flakes enabled.
2. Clone this repository:

   ```bash
   git clone https://github.com/nikitasadoviy-wq/NixOS-dotfiles.git
   cd NixOS-dotfiles
   ```

3. Review the selected host configuration in `hosts/<Host>/`, especially `variables.nix` and `hardware-configuration.nix`.
4. Check the flake and evaluate a host before attempting to apply it:

   ```bash
   nix flake metadata
   nix eval --show-trace .#nixosConfigurations.Default.config.system.build.toplevel.drvPath
   ```

Replace `Default` with `Singularity` to evaluate the other host.

> **Important:** This repository is under active development. Do not apply a configuration to a real machine without reviewing its hardware settings, user settings, boot configuration and installation scripts first. The host definitions are examples, not universal hardware configurations.

## License

This project is licensed under the [MIT License](LICENSE).

(C) [Sly-Harvey](https://github.com/Sly-Harvey/NixOS)
