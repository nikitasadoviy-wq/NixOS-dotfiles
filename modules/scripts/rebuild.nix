{ host, pkgs, ... }:
pkgs.writeShellScriptBin "rebuild" ''
  set -euo pipefail

  if [[ $EUID -eq 0 ]]; then
    echo "Run rebuild as your regular user, without sudo."
    exit 1
  fi

  if ! command -v rice-sync >/dev/null 2>&1; then
    echo "rice-sync is not installed. Run the rice installer again."
    exit 1
  fi

  sudo rice-sync --sync --host "${host}"
''
