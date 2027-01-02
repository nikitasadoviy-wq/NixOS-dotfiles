# NixOS Dotfiles

<p align="center">
  <img src="https://img.shields.io/badge/NixOS-unstable-5277C3?style=for-the-badge&logo=nixos&logoColor=white" alt="NixOS unstable" />
  <img src="https://img.shields.io/badge/Flakes-enabled-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white" alt="Nix Flakes" />
  <img src="https://img.shields.io/badge/Home--Manager-integrated-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white" alt="Home Manager" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-f5a97f?style=for-the-badge&logo=opensourceinitiative&logoColor=white" alt="MIT License" /></a>
</p>

A modular NixOS rice built with Nix Flakes and Home Manager. The desktop is based on **Hyprland**, with host-specific themes, panels, applications and hardware profiles.

This repository is a personal fork of [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS), substantially adapted for this setup. It is a configuration repository, not a standalone operating system or a universal one-click installer. Review the host settings and installation scripts before using it on another machine.

## Screenshots

<p align="center">
  <img src=".github/assets/preview1.png" alt="Desktop preview" width="100%" />
</p>
<p align="center">
  <img src=".github/assets/preview2.png" alt="Desktop preview" width="100%" />
</p>

<details>
<summary>More desktop previews</summary>
<p align="center">
  <img src=".github/assets/preview3.png" alt="Desktop preview" width="100%" />
  <img src=".github/assets/preview4.png" alt="Desktop preview" width="100%" />
  <img src=".github/assets/preview5.png" alt="Desktop preview" width="100%" />
</p>
</details>

## What's included

- **NixOS unstable** managed through Flakes, with Home Manager integrated into each host.
- **Hyprland** as the primary desktop, with an optional KDE Plasma 6 session for testing and troubleshooting.
- **Limine** as the UEFI bootloader, with the boot menu configured to retain up to 10 NixOS generations.
- **Kitty** as the only supported terminal.
- **Nixvim** as the configured Neovim distribution/editor.
- Host-selectable themes, panels, browsers, file managers and GPU driver profiles.
- Core system modules for networking, audio/desktop integration, fonts, printing, security, services, Flatpak and common runtime support.
- **nix-ld** with a curated set of common runtime libraries for running many prebuilt Linux binaries outside the Nix store.
- Optional gaming stack: Steam, Proton-GE, ProtonUp-Qt, Lutris, Heroic, XylarBlox, Ryubing, Wine and Gamescope, plus MangoHud.
- Development shell templates in `dev-shells/`.
- An interactive installer for an already-installed NixOS system.
- GitHub Actions checks for Nix and shell syntax, flake metadata and host evaluation.

## Desktop and host profile

The rice currently ships one supported profile: `Singularity`.

- Theme: Catppuccin
- Panel: Noctalia
- Browser: Zen Browser Beta
- Terminal: Kitty
- Editor: Nixvim
- File manager: Nemo
- GPU profile: selected during installation (NVIDIA, AMDGPU, Intel, NVK, generic modesetting or VMware guest tools)
- KDE Plasma 6: enabled for testing by default; toggle with `enablePlasma` in `variables.nix`.
- Gaming module: enabled

Host-specific settings are stored in `hosts/Singularity/variables.nix`. The main NixOS configuration is at the repository root in `configuration.nix`.

## Repository layout

```text
.
├── .github/              # CI workflows and preview images
├── dev-shells/           # Reusable Nix development shell templates
├── hosts/
│   └── Singularity/      # Host variables and host-specific packages
├── configuration.nix     # Main NixOS configuration entrypoint
├── modules/
│   ├── core/             # Boot, system, users, networking and services
│   ├── desktop/hyprland/ # Hyprland configuration and desktop programs
│   ├── hardware/         # GPU and storage profiles
│   ├── programs/         # Applications and CLI tools
│   ├── scripts/          # Helper commands
│   └── themes/           # Themes and wallpapers
├── overlays/             # Nixpkgs overlays
├── pkgs/                 # Local package definitions
├── flake.nix
├── flake.lock
└── install.sh
```

## Before installing

The flake defines one NixOS configuration, `Singularity`, for **x86_64-linux**. The `aarch64-linux` entry in the formatter's supported systems does not mean that an ARM NixOS host is configured.

Before deploying this rice to a machine:

1. Review `hosts/Singularity/variables.nix` for username, hostname, locale, timezone, GPU, Bluetooth and battery settings.
2. Generate a fresh `hardware-configuration.nix` on the target machine. Never reuse another computer's generated hardware configuration.
3. Review the boot, disk, filesystem, encryption and installer settings. The boot module uses **Limine with UEFI**; it does not configure GRUB or systemd-boot.
4. Understand what the installer will format or overwrite. Back up important data first.

The installer generates `hardware-configuration.nix` for the target machine directly in `/etc/nixos`. Existing files replaced during deployment are backed up under `/var/backups/nixos-dotfiles`; unrelated files in `/etc/nixos` are left untouched.

## Installation

### From an existing NixOS system

Clone the repository and run the installer as a regular user:

```bash
git clone https://github.com/nikitasadoviy-wq/NixOS-dotfiles.git
cd NixOS-dotfiles
./install.sh
```

The installer deploys only the NixOS rice into `/etc/nixos`; the source checkout is not copied there. `configuration.nix` and the flake live at the root of `/etc/nixos`, while the machine-generated `hardware-configuration.nix` is kept at that same root. The project currently ships one host profile: `Singularity`, with Hyprland as the primary session and an optional KDE Plasma 6 session controlled by `enablePlasma`. SDDM is the login manager. After a successful rebuild, the installer offers three optional GitHub SSH choices: restore the encrypted GitHub ED25519 key from USB, configure or generate an RSA 4096-bit GitHub key, or skip SSH setup (the default). The recovery helper restores only the GitHub key pair and a dedicated `github.com` SSH config; it validates the resulting SSH configuration and rolls back the key/config files if installation fails. It does not restore Windows-specific SSH settings or `known_hosts`. Recovery temporarily obtains `curl`, `age`, `unzip`, `util-linux` and OpenSSH through `nix shell` using the flake registry; the `identity.txt` decryption key stays on your USB drive and is never copied into the system.


## Evaluate and build a host

Inspect the configuration before switching:

```bash
nix flake metadata
nix eval --show-trace .#nixosConfigurations.Singularity.config.system.build.toplevel.drvPath
```

Build without activating:

```bash
nix build .#nixosConfigurations.Singularity.config.system.build.toplevel
```

Switch to a host configuration:

```bash
sudo nixos-rebuild switch --flake .#Singularity
```

`/etc/nixos` is the active configuration directory after installation. There is no separate `Default` profile or `rice-sync` helper; edit the deployed NixOS configuration directly.

## Boot and recovery

The shared boot module configures:

- Limine with UEFI support.
- EFI system partition mounted at `/boot`.
- A 5-second boot menu timeout.
- Up to 10 NixOS generations in the Limine menu.
- Limine's interactive editor disabled.

GRUB and systemd-boot are not the configured bootloaders in this rice. NixOS generations can also be inspected and rolled back with the standard NixOS generation tools.

## Gaming profile

Gaming is enabled per host through `games = true` in `hosts/<HOST>/variables.nix`. The module currently provides Steam with Proton-GE compatibility, ProtonUp-Qt, Lutris, Heroic, XylarBlox, Ryubing, Wine staging, Gamescope and MangoHud. Some packages or services may require additional setup or may have hardware-specific limitations.

The gaming module is optional and is enabled for `Singularity` through `games = true` in its variables file.

## Development shells

Templates live in `dev-shells/`. List the available templates with:

```bash
nix flake show
```

Create a project from a template:

```bash
nix flake new -t .#rust my-project
cd my-project
nix develop
```

Or initialise the current directory:

```bash
nix flake init -t .#rust
nix develop
```

Replace `rust` with a template name exposed by `nix flake show`. If a template uses direnv, run `direnv allow` in the project directory.

## Continuous integration

The GitHub Actions workflow checks:

1. Nix syntax for tracked `.nix` files.
2. Bash syntax for shell scripts.
3. Flake metadata and lock-file validity.
4. Evaluation of the `Singularity` NixOS configuration.

CI evaluates the system derivations; it does **not** perform full NixOS builds or test installation on physical hardware. Run a local build and review the resulting changes before deploying.

## Credits

- [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS) — upstream configuration and scripts this repository was forked from.
- [Hyprland](https://github.com/hyprwm/Hyprland) — Wayland compositor.
- [Limine](https://github.com/limine-bootloader/limine) — bootloader.
- [NixOS](https://nixos.org/) and [Home Manager](https://github.com/nix-community/home-manager).

## License

This project is distributed under the MIT License. See [LICENSE](LICENSE) for details.
