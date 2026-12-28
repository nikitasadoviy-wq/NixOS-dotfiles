{ host, pkgs, ... }:
pkgs.writeShellScriptBin "rebuild" ''
  set -euo pipefail

  if [[ $EUID -eq 0 ]]; then
    echo "Run rebuild as your regular user, without sudo."
    exit 1
  fi

  sudo nixos-rebuild switch --flake "/etc/nixos#${host}"
''
