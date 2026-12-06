{
  pkgs,
  terminal,
  ...
}:
pkgs.writeShellScriptBin "file-manager" ''
  term="${terminal}"
  case "$1" in
    nemo) exec nemo ;;
    thunar) exec thunar ;;
    superfile) exec "$term" --class "fileManager" -e superfile ;;
    yazi) exec "$term" --class "fileManager" -e yazi ;;
    lf) exec "$term" --class "fileManager" -e lf ;;
    *) echo "Unsupported file manager: $1" >&2; exit 2 ;;
  esac
''
