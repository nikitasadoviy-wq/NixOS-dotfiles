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
    superfile)
      if [ "$term" = "wezterm" ]; then
        exec wezterm start --class fileManager -- superfile
      else
        exec "$term" --class "fileManager" -e superfile
      fi
      ;;
    yazi)
      if [ "$term" = "wezterm" ]; then
        exec wezterm start --class fileManager -- yazi
      else
        exec "$term" --class "fileManager" -e yazi
      fi
      ;;
    lf)
      if [ "$term" = "wezterm" ]; then
        exec wezterm start --class fileManager -- lf
      else
        exec "$term" --class "fileManager" -e lf
      fi
      ;;
    *) echo "Unsupported file manager: $1" >&2; exit 2 ;;
  esac
''
