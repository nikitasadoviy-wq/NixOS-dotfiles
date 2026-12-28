#!/usr/bin/env bash
set -o pipefail

# Resolve the repository location before changing directories.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

# This installer configures an already-installed NixOS system; it does not partition disks or install from a live ISO.
if [ -d "/iso" ] || [ "$(findmnt -o FSTYPE -n /)" = "tmpfs" ]; then
  echo "This rice installer runs from an installed NixOS system, not the live ISO." >&2
  exit 1
fi

# The normal installer stages the repository in a root-owned, persistent location.
if [[ $EUID -eq 0 && "${NIXOS_DOTFILES_ROOT:-0}" != "1" ]]; then
  echo "Run this script as a regular user, without sudo. Exiting..."
  exit 1
fi

# Check if using NixOS. If not using NixOS, script will exit.
if [[ ! "$(grep -i nixos </etc/os-release)" ]]; then
  echo "This installation script only works on NixOS! Download an iso at https://nixos.org/download/"
  echo "Boot into an installed NixOS system before running this installer."
  exit 1
fi

# Deploy the rice itself to /etc/nixos; the source checkout remains outside the system config.
INSTALL_USER="\${SUDO_USER:-\${USER}}"
USER_HOME="$(getent passwd "$INSTALL_USER" | cut -d: -f6)"
if [[ -z "$USER_HOME" ]]; then
  echo "Cannot determine home directory for $INSTALL_USER." >&2
  exit 1
fi

if [[ "$SCRIPT_DIR" != "/etc/nixos" ]]; then
  sudo mkdir -p /etc/nixos
  sudo bash "$SCRIPT_DIR/scripts/deploy-config" "$SCRIPT_DIR" /etc/nixos
  sudo chown -R "$INSTALL_USER:$(id -gn "$INSTALL_USER")" /etc/nixos
fi

if [[ $EUID -ne 0 ]]; then
  exec sudo env NIXOS_DOTFILES_ROOT=1 bash /etc/nixos/install.sh
fi

cd /etc/nixos

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

success() {
  echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════════════╗${NC}"
  echo -e "${GREEN}║                                                                       ║${NC}"
  echo -e "${GREEN}║                    NixOS Installation Successful!                     ║${NC}"
  echo -e "${GREEN}║                                                                       ║${NC}"
  echo -e "${GREEN}║       Please reboot your system for the changes to take effect.       ║${NC}"
  echo -e "${GREEN}║                                                                       ║${NC}"
  echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════════════╝${NC}"
}

info() {
  echo -e "\n${GREEN}$1${NC}"
}

warn() {
  echo -e "${YELLOW}$1${NC}"
}

error() {
  echo -e "${RED}Error: $1${NC}" >&2
}

currentUser=$(logname)

setup_github_ssh() {
  local user_home ssh_dir key_path pub_path choice passphrase comment
  user_home="$(getent passwd "$currentUser" | cut -d: -f6)"
  ssh_dir="$user_home/.ssh"
  key_path="$ssh_dir/id_rsa"
  pub_path="$key_path.pub"

  info "GitHub SSH authentication (RSA 4096)"
  echo "1) Use an existing RSA key"
  echo "2) Generate a new RSA 4096 key"
  while true; do
    read -r -p "Choose key setup [1/2, default 2]: " choice
    choice="\${choice:-2}"
    case "$choice" in
      1)
        read -r -p "Path to existing private RSA key [$key_path]: " key_path
        key_path="\${key_path:-$ssh_dir/id_rsa}"
        [[ "$key_path" = /* ]] || key_path="$user_home/$key_path"
        pub_path="$key_path.pub"
        if [[ ! -f "$key_path" || ! -f "$pub_path" ]]; then
          error "Both the private key and its .pub file must exist."
          continue
        fi
        break
        ;;
      2)
        install -d -m 0700 -o "$currentUser" -g "$(id -gn "$currentUser")" "$ssh_dir"
        if [[ -e "$key_path" || -e "$pub_path" ]]; then
          read -r -p "$key_path already exists. Overwrite? (y/N): " overwrite
          if [[ ! "$overwrite" =~ ^[yY]$ ]]; then
            key_path="$ssh_dir/github_rsa"
            pub_path="$key_path.pub"
          fi
        fi
        comment="$currentUser@$(hostname)"
        echo "ssh-keygen will ask for an optional passphrase."
        if ! sudo -u "$currentUser" ssh-keygen -t rsa -b 4096 -C "$comment" -f "$key_path"; then
          error "RSA key generation failed."
          return 1
        fi
        pub_path="$key_path.pub"
        break
        ;;
      *) error "Choose 1 or 2." ;;
    esac
  done

  if [[ ! -f "$key_path" || ! -f "$pub_path" ]]; then
    error "SSH key pair was not found."
    return 1
  fi

  if ! ssh-keygen -lf "$pub_path" 2>/dev/null | grep -q ' RSA '; then
    error "The selected public key is not an RSA key."
    return 1
  fi

  chown "$currentUser:$(id -gn "$currentUser")" "$key_path" "$pub_path"
  chmod 0600 "$key_path"
  chmod 0644 "$pub_path"
  info "Add this public key to GitHub: Settings → SSH and GPG keys → New SSH key"
  cat "$pub_path"
  echo
  read -r -p "Press Enter after adding the public key to GitHub..."
  local ssh_test
  ssh_test="$(sudo -u "$currentUser" ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 || true)"
  if grep -q "successfully authenticated" <<<"$ssh_test"; then
    info "GitHub SSH authentication is working."
  else
    warn "GitHub SSH authentication was not confirmed. Check that the public key was added to the correct GitHub account."
    printf '%s\n' "$ssh_test"
  fi
}

# Install the game wallpaper collection into the user's Pictures directory.
user_home=$(getent passwd "$currentUser" | cut -d: -f6)
wallpaper_source="/etc/nixos/modules/themes/wallpapers/games"
if [[ -n "$user_home" && -d "$wallpaper_source" ]]; then
  wallpaper_destination="$user_home/Pictures/Wallpapers/Games"
  install -d -o "$currentUser" -g "$(id -gn "$currentUser")" "$wallpaper_destination"
  cp -a "$wallpaper_source/." "$wallpaper_destination/"
  chown -R "$currentUser:$(id -gn "$currentUser")" "$user_home/Pictures/Wallpapers"
  info "Game wallpapers copied to $wallpaper_destination"
else
  warn "Could not locate the user's home directory or the game wallpaper collection; skipping wallpaper copy."
fi

choose_drivers() {
  local host="$1"
  local driver_file driver_name driver_choice selected_driver
  local -a available_drivers=()

  # Discover drivers from the module/profile directory structure.
  for driver_file in ./modules/hardware/video/*.nix; do
    [ -f "$driver_file" ] || continue
    driver_name="$(basename "$driver_file" .nix)"
    if [ -f "./modules/hardware/video/profiles/$driver_name/variables.nix" ]; then
      available_drivers+=("$driver_name")
    fi
  done

  if [ "${#available_drivers[@]}" -eq 0 ]; then
    error "No complete GPU driver profiles found."
    return 1
  fi

  info "Choose a GPU driver profile:"
  for i in "${!available_drivers[@]}"; do
    printf '  %d) %s\n' "$((i + 1))" "${available_drivers[$i]}"
  done
  echo "Each driver uses its settings from modules/hardware/video/profiles/<driver>/variables.nix."

  while true; do
    read -r -p "Enter choice (1-${#available_drivers[@]}): " driver_choice
    if [[ "$driver_choice" =~ ^[0-9]+$ ]] &&
      [ "$driver_choice" -ge 1 ] &&
      [ "$driver_choice" -le "${#available_drivers[@]}" ]; then
      selected_driver="${available_drivers[$((driver_choice - 1))]}"
      break
    fi
    error "Invalid choice. Select a number from 1 to ${#available_drivers[@]}."
  done

  if ! grep -qE '^[[:space:]]*videoDriver[[:space:]]*=' "./hosts/$host/variables.nix"; then
    error "videoDriver is missing from ./hosts/$host/variables.nix."
    return 1
  fi

  sed -i -E "s|^[[:space:]]*videoDriver[[:space:]]*=.*;|  videoDriver = \"$selected_driver\"; # nvidia, amdgpu, intel, nvk|" "./hosts/$host/variables.nix"
  info "Selected GPU profile: $selected_driver"
  info "Driver settings: modules/hardware/video/profiles/$selected_driver/variables.nix"
}
open_variables() {
  local selected_host="$1"

  # Find available editor and open
  for editor in "${EDITOR}" nano vim vi; do
    if command -v "$editor" &>/dev/null; then
      $editor "./hosts/$selected_host/variables.nix"
      break
    fi
  done
}

selected_host="Singularity"

info "Using host: $selected_host"

choose_drivers "$selected_host" || exit 1

sed -i -e "s/username = .*;/username = \"$currentUser\";/" "./hosts/$selected_host/variables.nix"

read -p "Edit variables.nix for host: $selected_host? (Y/n): " edit_vars
if [[ ! "$edit_vars" =~ ^[nN]$ ]]; then
  open_variables "$selected_host"
fi

# Always detect hardware on this machine. Do not copy a possibly stale file from /etc/nixos.
info "Generating hardware configuration for host '$selected_host'..."
hardware_tmp="$(mktemp)"
if ! sudo nixos-generate-config --show-hardware-config | sudo tee "$hardware_tmp" >/dev/null; then
  sudo rm -f "$hardware_tmp"
  error "Failed to generate hardware configuration for this machine."
  exit 1
fi
sudo chown "$currentUser:$(id -gn "$currentUser")" "$hardware_tmp"
mv "$hardware_tmp" "./hardware-configuration.nix" || {
  error "Failed to install generated hardware configuration."
  exit 1
}

chown -R "$currentUser:$(id -gn "$currentUser")" /etc/nixos

info "Building NixOS configuration for host: $selected_host"
sudo nixos-rebuild boot --flake "/etc/nixos#$selected_host"

if [ $? -eq 0 ]; then
  echo
  setup_github_ssh || warn "GitHub SSH setup was skipped or failed; you can configure it later."
  echo
  info "Set a local password for $currentUser"
  if ! passwd "$currentUser"; then
    warn "Could not set the password. Run 'passwd' before rebooting."
  fi
  echo
  success
else
  error "NixOS rebuild failed."
  exit 1
fi
