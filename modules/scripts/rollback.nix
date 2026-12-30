{ pkgs, ... }:
pkgs.writeShellScriptBin "rollback" ''
  set -euo pipefail

  RED='\033[0;31m'
  GREEN='\033[0;32m'
  NC='\033[0m'

  info() {
    printf '\n%b%s%b\n' "$GREEN" "$1" "$NC"
  }

  error() {
    printf '%bError: %s%b\n' "$RED" "$1" "$NC" >&2
  }

  profile="/nix/var/nix/profiles/system"

  if [[ $# -ne 1 ]]; then
    error "Usage: rollback <generation>"
    echo "Available generations:"
    nix-env --list-generations --profile "$profile"
    exit 2
  fi

  generation="$1"
  if [[ ! "$generation" =~ ^[1-9][0-9]*$ ]]; then
    error "Generation must be a positive integer."
    exit 2
  fi

  generation_link="''${profile}-''${generation}-link"
  if [[ ! -e "$generation_link" ]]; then
    error "Generation '$generation' does not exist."
    echo "Available generations:"
    nix-env --list-generations --profile "$profile"
    exit 1
  fi

  if [[ $EUID -ne 0 ]] && ! command -v sudo >/dev/null 2>&1; then
    error "sudo is required to switch system generations."
    exit 1
  fi

  info "Switching to NixOS generation $generation..."

  if [[ $EUID -eq 0 ]]; then
    nix-env --profile "$profile" --switch-generation "$generation"
    "$profile/bin/switch-to-configuration" switch
  else
    sudo nix-env --profile "$profile" --switch-generation "$generation"
    sudo "$profile/bin/switch-to-configuration" switch
  fi

  info "Successfully switched to generation $generation."
''
