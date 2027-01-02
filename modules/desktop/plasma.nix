{ ... }:
{
  # Optional Plasma session for testing/troubleshooting; Hyprland stays enabled.
  services.desktopManager.plasma6.enable = true;

  # Home Manager's global Qt theme exports GTK3/Kvantum and a profile-wide
  # QT_PLUGIN_PATH. Plasma must use the Qt plugins shipped with its own
  # Qt build, otherwise it can pick up an incompatible plugin from another
  # profile (for example a different Qt 6 minor version).
  home-manager.sharedModules = [
    (_: {
      xdg.configFile."plasma-workspace/env/00-nixos-qt-session.sh" = {
        executable = true;
        text = ''
          unset QT_PLUGIN_PATH
          unset QT_QPA_PLATFORMTHEME
          unset QT_STYLE_OVERRIDE
        '';
      };
    })
  ];

  # Plasma defaults to power-profiles-daemon. TLP is the system power manager,
  # so use TLP's compatible PPD interface instead of running both daemons.
  services.power-profiles-daemon.enable = false;
  services.tlp.pd.enable = true;
}
