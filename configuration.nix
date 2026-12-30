{ lib, ... }:
let
  vars = import ./hosts/Singularity/variables.nix;
in
{
  imports =
    lib.optional (builtins.pathExists ./hardware-configuration.nix) ./hardware-configuration.nix
    ++ [
      ./hosts/Singularity/host-packages.nix

      # Core modules
      ./modules/scripts
      ./modules/core/boot.nix
      ./modules/core/bash.nix
      ./modules/core/zsh.nix
      ./modules/core/starship.nix
      ./modules/core/fonts.nix
      ./modules/core/hardware.nix
      ./modules/core/zram.nix
      ./modules/core/network.nix
      ./modules/core/dns.nix
      ./modules/core/nh.nix
      ./modules/core/packages.nix
      ./modules/core/printing.nix
      ./modules/core/sddm.nix
      ./modules/core/security.nix
      ./modules/core/services.nix
      ./modules/core/system.nix
      ./modules/core/users.nix
      ./modules/core/syncthing.nix
      ./modules/core/jellyfin.nix
      ./modules/core/flatpak.nix

      # Hardware and desktop
      ./modules/hardware/video/${vars.videoDriver}.nix
      ./modules/desktop/hyprland
      ./modules/programs/browser/${vars.browser}
      ./modules/programs/terminal/kitty
      ./modules/programs/editor/${vars.editor}
      ./modules/programs/file-manager/${vars.fileManager}
      ./modules/programs/cli/git.nix
      ./modules/programs/cli/tmux
      ./modules/programs/cli/direnv
      ./modules/programs/cli/lazygit
      ./modules/programs/cli/cava
      ./modules/programs/cli/btop
      ./modules/programs/media/discord
      ./modules/programs/media/spicetify
      ./modules/programs/media/thunderbird
      ./modules/programs/media/mpv
      ./modules/programs/misc/tlp
      ./modules/programs/misc/lact
    ]
    ++ lib.optional (vars.games == true) ./modules/core/games.nix
    ++ lib.optional (vars.enablePlasma == true) ./modules/desktop/plasma.nix;
}
