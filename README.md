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

## Screenshots

<p align="center">
  <img src=".github/assets/preview1.png" alt="Desktop screenshot 1" width="100%" />
</p>

<p align="center">
  <img src=".github/assets/preview2.png" alt="Desktop screenshot 2" width="100%" />
</p>

<details>
<summary>More screenshots</summary>

<p align="center">
  <img src=".github/assets/preview3.png" alt="Desktop screenshot 3" width="100%" />
</p>

<p align="center">
  <img src=".github/assets/preview4.png" alt="Desktop screenshot 4" width="100%" />
</p>

<p align="center">
  <img src=".github/assets/preview5.png" alt="Desktop screenshot 5" width="100%" />
</p>

</details>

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
- Custom system, launcher, network and desktop helper commands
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

## Custom commands

The original configuration includes helper commands installed by its script and shell modules.

### System management

| Command | Description |
| --- | --- |
| `rebuild` | Updates the current host's username and hardware configuration in the flake, stages the hardware file, then runs `nixos-rebuild switch`. |
| `list-gens` | Lists available NixOS generations. |
| `rollback <N>` | Switches to generation `N`; uses `nh` when available and otherwise calls that generation's switch script. |
| `sysup` | Updates the flake at `~/NixOS` and then runs `rebuild`. This original alias assumes the repository is located at `~/NixOS`. |
| `update-input` | Runs `nix flake update` for the specified inputs. |
| `find-store-path <attr>` | Evaluates a Nixpkgs attribute and prints its store path. |

Example:

```bash
list-gens
rollback 12
rebuild
```

### Launcher and desktop helpers

| Command | Description |
| --- | --- |
| `launcher drun` | Search and launch applications with Rofi. |
| `launcher window` | Switch between open windows. |
| `launcher file` | Browse files with Rofi. |
| `launcher tmux` | Select a tmux session. |
| `launcher wallpaper` | Browse and set a wallpaper. |
| `launcher emoji` | Search for and insert emoji. |
| `launcher games` | Open the games launcher. |
| `keybinds-show` | Search and display configured Hyprland keybinds in Rofi. |
| `network` | Scan for Wi-Fi networks and connect using an interactive terminal selector. |
| `driverinfo` | Display Vulkan device and driver information. |

### Terminal and file helpers

| Command | Description |
| --- | --- |
| `tmux-sessionizer [directory]` | Find a project directory with fzf and open or switch to its tmux session. |
| `ex <archive>` | Extract supported archive formats. Multiple files can be passed. |
| `fnew <template> <directory>` | Create a project from one of the repository's dev-shell templates, enter it and allow direnv. |
| `finit <template>` | Initialize the current directory from a dev-shell template and allow direnv. |
| `cdown <N>` | Run a terminal countdown. |
| `tml` | List tmux sessions. |
| `tma` | Attach to a tmux session. |
| `tms` | Select a tmux session with fzf and attach to it. |

### Shell aliases

The Bash and Zsh modules also define these convenience aliases:

| Alias | Expands to / Description |
| --- | --- |
| `cls` | Clear the terminal. |
| `l`, `ls`, `ll`, `ld`, `tree` | Different `eza` directory listings. |
| `nv` / `vc` | Launch Neovim / VS Code with GPU acceleration disabled. |
| `nf` / `ff` | Launch microfetch / fastfetch. |
| `cp`, `mv`, `rm` | Interactive, verbose file-operation variants. |
| `bc` | Start bc in quiet mode with math library. |
| `mkd` | Create directories, including parent directories. |
| `tp` / `tpr` | Move files to trash / restore trashed files. |
| `pokemon` | Display random Pokémon in the terminal. |
| `dots` | Change to `~/NixOS`. |
| `games`, `work`, `media`, `projects`, `proj`, `dev` | Jump to the author's configured directories under `/mnt`. |

The aliases and scripts are defined in `modules/core/bash.nix`, `modules/core/zsh.nix` and `modules/scripts/`. Some shortcuts contain paths or assumptions from the original author's setup and may need adjusting on another machine.

## Managing hosts

Run the installer to select or create a host:

```bash
./install.sh
```

For manual host creation:

1. Copy `hosts/Default` to a new directory (for example, `hosts/Laptop`).
2. Edit the new host's `variables.nix` and `host-packages.nix`.
3. Register it in `flake.nix`:

   ```nix
   nixosConfigurations = {
     Default = mkHost "Default";
     Laptop = mkHost "Laptop";
   };
   ```

4. Track the new host with Git:

   ```bash
   git add hosts/Laptop
   ```

5. Evaluate the new host before rebuilding.

## Rebuilding and rollbacks

You can apply configuration changes using the Hyprland shortcut `Super + U`, the `rebuild` helper, `nixos-rebuild` or `nh`.

```bash
sudo nixos-rebuild switch --flake .#<HOST>
nh os switch --hostname <HOST>
```

Replace `<HOST>` with the host name, such as `Default`.

To view generations and roll back:

```bash
list-gens
rollback <GENERATION>
```

## Keybindings

View configured keybindings with `Super + ?` or `Super + Ctrl + K`.

## Development shells

Pre-configured development shells for many languages are included.

Create a new project from a template:

```bash
nix flake new -t .#<TEMPLATE_NAME> <PROJECT_NAME>
cd <PROJECT_NAME>
nix develop
```

Initialize an existing directory:

```bash
nix flake init -t .#<TEMPLATE_NAME>
nix develop
```

Templates are defined in `dev-shells/`. If you use direnv, run `direnv allow` in the project directory.

## Credits and inspiration

| Credit | Reason |
| --- | --- |
| [Sly-Harvey](https://github.com/Sly-Harvey/NixOS) | Original NixOS configuration and custom scripts |
| Hyprland-Dots | Scripts and Waybar templates |
| HyDE | Additional scripts |
| Rofi | Launcher styles |
| dev-templates | Development templates |
| Vimjoyer | NixOS tutorials |

## License

This project is licensed under the [MIT License](LICENSE).

(C) [Sly-Harvey](https://github.com/Sly-Harvey/NixOS)
