#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

# This installer configures an installed NixOS system; it does not install from a live ISO.
if [[ -d /iso ]] || [[ "$(findmnt -o FSTYPE -n / 2>/dev/null || true)" == "tmpfs" ]]; then
  echo "This installer must be run from an installed NixOS system, not the live ISO." >&2
  exit 1
fi

if [[ $EUID -eq 0 && "${NIXOS_DOTFILES_ROOT:-0}" != "1" ]]; then
  echo "Run this script as a regular user, without sudo." >&2
  exit 1
fi

if ! grep -qi nixos /etc/os-release; then
  echo "This installer only works on NixOS. Install NixOS first." >&2
  exit 1
fi

# This installer is interactive. Keep every prompt attached to the controlling
# terminal, including after the privilege-escalation re-exec below.
if [[ ! -r /dev/tty || ! -w /dev/tty ]]; then
  echo "An interactive terminal is required. Run this installer from a terminal." >&2
  exit 1
fi
exec </dev/tty

INSTALL_USER="${SUDO_USER:-${USER:-}}"
USER_HOME="$(getent passwd "$INSTALL_USER" | cut -d: -f6)"
if [[ -z "$INSTALL_USER" || -z "$USER_HOME" ]]; then
  echo "Cannot determine the installing user's account and home directory." >&2
  exit 1
fi

# Deploy only the rice itself; do not copy the repository metadata.
if [[ "$SCRIPT_DIR" != "/etc/nixos" ]]; then
  sudo mkdir -p /etc/nixos
  sudo bash "$SCRIPT_DIR/scripts/deploy-config" "$SCRIPT_DIR" /etc/nixos
  sudo chown "$INSTALL_USER:$(id -gn "$INSTALL_USER")" /etc/nixos
fi

if [[ $EUID -ne 0 ]]; then
  exec sudo env NIXOS_DOTFILES_ROOT=1 bash /etc/nixos/install.sh </dev/tty
fi

cd /etc/nixos

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info() {
  printf '\n%b%s%b\n' "$GREEN" "$1" "$NC"
}

warn() {
  printf '%b%s%b\n' "$YELLOW" "$1" "$NC" >&2
}

error() {
  printf '%bError: %s%b\n' "$RED" "$1" "$NC" >&2
}

success() {
  printf '%b\n' "╔═══════════════════════════════════════════════════════════════════════╗"
  printf '%b\n' "║                    NixOS configuration installed                     ║"
  printf '%b\n' "║          Reboot the system to start the new configuration.           ║"
  printf '%b\n' "╚═══════════════════════════════════════════════════════════════════════╝"
}

detect_prime_bus_ids() {
  info "Detecting graphics devices and generating PRIME Bus IDs..."

  if command -v lspci >/dev/null 2>&1; then
    bash ./scripts/detect-prime-bus-ids
  else
    warn "pciutils is not installed; obtaining lspci temporarily through Nix."
    nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#pciutils -c bash ./scripts/detect-prime-bus-ids
  fi
}

currentUser="${SUDO_USER:-$(logname 2>/dev/null || true)}"
if [[ -z "$currentUser" ]]; then
  error "Cannot determine the original user. Run the installer from a regular user account."
  exit 1
fi

user_home="$(getent passwd "$currentUser" | cut -d: -f6)"
user_group="$(id -gn "$currentUser")"
if [[ -z "$user_home" ]]; then
  error "Cannot determine the home directory for $currentUser."
  exit 1
fi

setup_github_ssh() {
  local openssh_path ssh_keygen ssh_bin ssh_dir key_path pub_path choice comment
  local overwrite alternative key_type private_public public_key config_key_path
  local user_config config_dir config_tmp github_config ssh_test
  local candidate selected_index
  local -a discovered_keys=()

  local setup_choice

  info "GitHub SSH setup"
  echo "  1) Restore encrypted GitHub ED25519 key from USB"
  echo "  2) Configure or generate a new RSA 4096 GitHub key"
  echo "  3) Skip SSH setup"
  read -r -p "Choose SSH setup [1/2/3, default 3]: " setup_choice
  setup_choice="${setup_choice:-3}"

  case "$setup_choice" in
    1)
      if ! nix --extra-experimental-features 'nix-command flakes' shell \
        nixpkgs#curl nixpkgs#age nixpkgs#unzip nixpkgs#util-linux nixpkgs#openssh \
        -c bash ./scripts/restore-github-key "$currentUser" "$user_home"; then
        error "SSH backup recovery failed."
        return 1
      fi
      return 0
      ;;
    2)
      info "GitHub SSH authentication (RSA 4096)"
      ;;
    3)
      info "Skipping GitHub SSH setup."
      return 0
      ;;
    *)
      error "Invalid SSH setup choice."
      return 1
      ;;
  esac

  if ! openssh_path="$(nix --extra-experimental-features 'nix-command flakes' build --no-link --print-out-paths nixpkgs#openssh)"; then
    error "Could not obtain OpenSSH tools from Nix."
    return 1
  fi
  ssh_keygen="$openssh_path/bin/ssh-keygen"
  ssh_bin="$openssh_path/bin/ssh"

  ssh_dir="$user_home/.ssh"
  install -d -m 0700 -o "$currentUser" -g "$user_group" "$ssh_dir"

  # Discover standard RSA private-key names in ~/.ssh. Only offer complete
  # private/public pairs whose public key is RSA 4096-bit.
  for candidate in "$ssh_dir/id_rsa" "$ssh_dir"/id_rsa_*; do
    [[ -f "$candidate" && -f "$candidate.pub" ]] || continue
    if key_type="$(sudo -u "$currentUser" "$ssh_keygen" -lf "$candidate.pub" 2>/dev/null)" &&
      [[ "$key_type" == *"(RSA)"* ]] &&
      [[ "$(awk '{print $1}' <<<"$key_type")" == "4096" ]]; then
      discovered_keys+=("$candidate")
    fi
  done

  if (( ${#discovered_keys[@]} > 0 )); then
    info "Found existing RSA 4096 key pair(s):"
    for i in "${!discovered_keys[@]}"; do
      printf '  %d) %s\n' "$((i + 1))" "${discovered_keys[$i]}"
    done
    echo "  m) Enter a key path manually"
    echo "  g) Generate a new RSA 4096 key"

    if (( ${#discovered_keys[@]} == 1 )); then
      read -r -p "Choose key [1/m/g, default 1]: " choice
      choice="${choice:-1}"
    else
      read -r -p "Choose key [1-${#discovered_keys[@]}/m/g]: " choice
    fi

    if [[ "$choice" =~ ^[0-9]+$ ]] &&
      (( choice >= 1 && choice <= ${#discovered_keys[@]} )); then
      key_path="${discovered_keys[$((choice - 1))]}"
      choice="existing"
    elif [[ "$choice" == "m" || "$choice" == "M" ]]; then
      read -r -p "Path to existing private RSA key: " key_path
      if [[ -z "$key_path" ]]; then
        error "No key path was entered."
        return 1
      fi
      choice="existing"
    elif [[ "$choice" == "g" || "$choice" == "G" ]]; then
      choice="generate"
    else
      error "Invalid key selection."
      return 1
    fi
  else
    warn "No RSA 4096 key pair was found in $ssh_dir."
    echo "1) Enter an existing private key path"
    echo "2) Generate a new RSA 4096-bit key"
    read -r -p "Choose key setup [1/2, default 1]: " choice
    choice="${choice:-1}"

    case "$choice" in
      1)
        read -r -p "Path to existing private RSA key: " key_path
        if [[ -z "$key_path" ]]; then
          error "No key path was entered."
          return 1
        fi
        choice="existing"
        ;;
      2)
        choice="generate"
        ;;
      *)
        error "Choose 1 or 2."
        return 1
        ;;
    esac
  fi

  if [[ "$choice" == "existing" ]]; then
    if [[ "$key_path" == "~/"* ]]; then
      key_path="$user_home/${key_path#~/}"
    elif [[ "$key_path" == "~" ]]; then
      key_path="$user_home"
    elif [[ "$key_path" != /* ]]; then
      key_path="$user_home/$key_path"
    fi
    pub_path="$key_path.pub"
    if [[ ! -f "$key_path" || ! -f "$pub_path" ]]; then
      error "Both the private key and its .pub file must exist."
      return 1
    fi
  else
    key_path="$ssh_dir/id_rsa"
    pub_path="$key_path.pub"
    if [[ -e "$key_path" || -e "$pub_path" ]]; then
      key_path="$ssh_dir/id_rsa_github"
      pub_path="$key_path.pub"
      if [[ -e "$key_path" || -e "$pub_path" ]]; then
        read -r -p "Alternative private key path [$key_path]: " alternative
        key_path="${alternative:-$key_path}"
        if [[ "$key_path" == "~/"* ]]; then
          key_path="$user_home/${key_path#~/}"
        elif [[ "$key_path" != /* ]]; then
          key_path="$user_home/$key_path"
        fi
        pub_path="$key_path.pub"
      fi
    fi
    if [[ -e "$key_path" || -e "$pub_path" ]]; then
      error "The selected key path already exists; choose another path."
      return 1
    fi
    install -d -m 0700 -o "$currentUser" -g "$user_group" "$(dirname -- "$key_path")"
    comment="$currentUser@$(hostname)"
    echo "ssh-keygen will ask for an optional passphrase."
    if ! sudo -u "$currentUser" "$ssh_keygen" -t rsa -b 4096 -C "$comment" -f "$key_path"; then
      error "RSA key generation failed."
      return 1
    fi
    pub_path="$key_path.pub"
  fi

  if [[ ! -f "$key_path" || ! -f "$pub_path" ]]; then
    error "The selected SSH key pair was not found."
    return 1
  fi

  if ! key_type="$("$ssh_keygen" -lf "$pub_path" 2>/dev/null)"; then
    error "The public key is invalid."
    return 1
  fi
  if [[ "$key_type" != *"(RSA)"* ]]; then
    error "The selected public key is not an RSA key."
    return 1
  fi
  if [[ "$(awk '{print $1}' <<<"$key_type")" != "4096" ]]; then
    error "The selected RSA key must be 4096 bits. Choose another key or generate a new RSA 4096-bit key."
    return 1
  fi

  # Verify that the private key matches its public key. ssh-keygen may ask for
  # the key's passphrase here if the private key is encrypted.
  if ! private_public="$(sudo -u "$currentUser" "$ssh_keygen" -y -f "$key_path" | awk '{print $1 " " $2}')"; then
    error "Could not read the private key or its passphrase was incorrect."
    return 1
  fi
  public_key="$(awk '{print $1 " " $2}' "$pub_path")"
  if [[ "$private_public" != "$public_key" ]]; then
    error "The private key does not match its .pub file."
    return 1
  fi

  chown "$currentUser:$user_group" "$key_path" "$pub_path"
  chmod 0600 "$key_path"
  chmod 0644 "$pub_path"

  # Store the selected key path in the user's SSH config, preserving existing settings.
  config_dir="$ssh_dir/config.d"
  user_config="$ssh_dir/config"
  install -d -m 0700 -o "$currentUser" -g "$user_group" "$config_dir"
  config_key_path="${key_path//\\/\\\\}"
  config_key_path="${config_key_path//\"/\\\"}"
  # Never overwrite an existing config.d file owned by the user.
  github_config="$config_dir/90-github-dotfiles.conf"
  if [[ -e "$github_config" ]]; then
    local suffix=1
    while [[ -e "$config_dir/90-github-dotfiles-$suffix.conf" ]]; do
      suffix=$((suffix + 1))
    done
    github_config="$config_dir/90-github-dotfiles-$suffix.conf"
  fi
  printf 'Host github.com\n  IdentityFile "%s"\n  IdentitiesOnly yes\n  AddKeysToAgent yes\n' "$config_key_path" \
    > "$github_config"

  config_tmp="$(mktemp)"
  {
    printf 'Include ~/.ssh/config.d/*.conf\n'
    if [[ -f "$user_config" ]]; then
      awk '$0 != "Include ~/.ssh/config.d/*.conf" { print }' "$user_config"
    fi
  } > "$config_tmp"
  install -m 0600 -o "$currentUser" -g "$user_group" "$config_tmp" "$user_config"
  rm -f "$config_tmp"
  chown "$currentUser:$user_group" "$github_config"
  chmod 0600 "$github_config"

  info "Add this public key to GitHub: Settings → SSH and GPG keys → New SSH key"
  cat "$pub_path"
  echo
  read -r -p "Press Enter after adding the public key to GitHub..." _

  ssh_test="$(sudo -u "$currentUser" "$ssh_bin" -o StrictHostKeyChecking=accept-new -i "$key_path" -o IdentitiesOnly=yes -T git@github.com 2>&1 || true)"
  if grep -q "successfully authenticated" <<<"$ssh_test"; then
    info "GitHub SSH authentication is working."
  else
    warn "GitHub SSH authentication was not confirmed. Check that the public key was added to the correct account."
    printf '%s\n' "$ssh_test"
  fi
}
choose_drivers() {
  local driver_file driver_name driver_choice selected_driver
  local -a available_drivers=()

  for driver_file in ./modules/hardware/video/*.nix; do
    [[ -f "$driver_file" ]] || continue
    driver_name="$(basename "$driver_file" .nix)"
    if [[ -f "./modules/hardware/video/profiles/$driver_name/variables.nix" ]]; then
      available_drivers+=("$driver_name")
    fi
  done

  if [[ ${#available_drivers[@]} -eq 0 ]]; then
    error "No complete GPU driver profiles were found."
    return 1
  fi

  info "Choose a GPU driver profile:"
  for i in "${!available_drivers[@]}"; do
    printf '  %d) %s\n' "$((i + 1))" "${available_drivers[$i]}"
  done

  while true; do
    read -r -p "Enter choice (1-${#available_drivers[@]}): " driver_choice
    if [[ "$driver_choice" =~ ^[0-9]+$ ]] &&
      (( driver_choice >= 1 && driver_choice <= ${#available_drivers[@]} )); then
      selected_driver="${available_drivers[$((driver_choice - 1))]}"
      break
    fi
    error "Invalid choice."
  done

  if ! grep -qE '^[[:space:]]*videoDriver[[:space:]]*=' "./hosts/Singularity/variables.nix"; then
    error "videoDriver is missing from hosts/Singularity/variables.nix."
    return 1
  fi

  sed -i -E "s|^[[:space:]]*videoDriver[[:space:]]*=.*;|  videoDriver = \"$selected_driver\"; # nvidia, amdgpu, intel, nvk, modesetting, vmware|" "./hosts/Singularity/variables.nix"
  info "Selected GPU profile: $selected_driver"
}

open_variables() {
  local editor
  for editor in "${EDITOR:-}" nano vim vi; do
    [[ -n "$editor" ]] || continue
    if command -v "$editor" >/dev/null 2>&1; then
      "$editor" "./hosts/Singularity/variables.nix" </dev/tty
      return 0
    fi
  done
  error "No supported terminal editor was found. Install nano or vim, then rerun the installer."
  return 1
}

# Singularity is the only NixOS host. Hardware differences are selected only
# through the video-driver profile; do not create or infer separate VM/laptop hosts.
selected_host="Singularity"
variables_file="./hosts/$selected_host/variables.nix"
if [[ ! -f "$variables_file" ]]; then
  error "Required host variables file not found: $variables_file"
  exit 1
fi
info "Using host: $selected_host"

choose_drivers || exit 1

sed -i -e "s/username = .*;/username = \"$currentUser\";/" "$variables_file"

if ! read -r -p "Edit variables.nix for host: $selected_host? (Y/n): " edit_vars </dev/tty; then
  error "Could not read the variables.nix choice from the terminal; stopping before the build."
  exit 1
fi
if [[ ! "$edit_vars" =~ ^[nN]$ ]]; then
  open_variables || exit 1
fi

# Validate the final profile after any manual edits, then detect PRIME only
# when the selected driver is NVIDIA.
selected_driver="$(sed -nE 's/^[[:space:]]*videoDriver[[:space:]]*=[[:space:]]*"([^"]+)".*/\1/p' "$variables_file")"
if [[ -z "$selected_driver" || ! -f "./modules/hardware/video/$selected_driver.nix" || ! -f "./modules/hardware/video/profiles/$selected_driver/variables.nix" ]]; then
  error "The selected GPU driver profile is incomplete or invalid: ${selected_driver:-empty}"
  exit 1
fi
if [[ "$selected_driver" == "nvidia" ]]; then
  detect_prime_bus_ids || exit 1
else
  printf '{ }\n' > ./modules/hardware/video/prime-bus-ids.nix
fi

info "Generating hardware configuration for host '$selected_host'..."
hardware_tmp="$(mktemp /etc/nixos/hardware-configuration.nix.XXXXXX)"
if ! sudo nixos-generate-config --show-hardware-config | sudo tee "$hardware_tmp" >/dev/null; then
  sudo rm -f "$hardware_tmp"
  error "Failed to generate hardware configuration for this machine."
  exit 1
fi
if [[ -f ./hardware-configuration.nix ]]; then
  hardware_backup_dir="/var/backups/nixos-dotfiles"
  hardware_backup=""
  install -d -m 0700 "$hardware_backup_dir"
  hardware_backup="$(mktemp "$hardware_backup_dir/hardware-configuration.XXXXXX.nix")"
  cp -a ./hardware-configuration.nix "$hardware_backup"
  info "Previous hardware configuration backed up to $hardware_backup"
fi
chown "$currentUser:$user_group" "$hardware_tmp"
mv -f "$hardware_tmp" ./hardware-configuration.nix
chown "$currentUser:$user_group" /etc/nixos

info "Building NixOS configuration for host: $selected_host"
if sudo nixos-rebuild boot --flake "/etc/nixos#$selected_host"; then
  echo
  setup_github_ssh || warn "GitHub SSH setup was skipped or failed; you can configure it later."
  echo
  read -r -p "Change the local password for $currentUser now? (y/N): " change_password
  if [[ "$change_password" =~ ^[yY]$ ]]; then
    if ! passwd "$currentUser"; then
      warn "Could not change the password."
    fi
  else
    info "Keeping the current local password."
  fi
  echo
  success
else
  error "NixOS rebuild failed."
  exit 1
fi
