{ pkgs, ... }:
pkgs.writeShellScriptBin "keyboardswitch" ''
  hyprctl switchxkblayout all next

  active_layout="$(
    hyprctl -j devices |
      ${pkgs.jq}/bin/jq -r '.keyboards[]? | select(.main == true) | .active_keymap'
  )"

  if [ -n "$active_layout" ]; then
    ${pkgs.libnotify}/bin/notify-send \
      -a "System" \
      -r 91190 \
      -t 1000 \
      -i "$HOME/.config/hypr/icons/keyboard.svg" \
      "Keyboard layout" "$active_layout"
  fi
''
