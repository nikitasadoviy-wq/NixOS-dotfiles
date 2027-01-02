{ ... }:
{
  # Optional Plasma session for testing/troubleshooting; Hyprland stays enabled.
  services.desktopManager.plasma6.enable = true;

  # Plasma's NixOS module enables the system Qt integration and provides
  # plugin/QML paths from the system profile. Home Manager's separate Qt
  # integration adds another set from the user profile (including Qt 5 and 6),
  # which can make Plasma load plugins built against a different Qt version.
  # Keep HM from overriding the system-managed Qt environment while Plasma
  # is enabled. Disabling this optional Plasma module restores the HM Qt theme.
  home-manager.sharedModules = [
    ({ lib, ... }: {
      qt.enable = lib.mkForce false;
    })
  ];

  # Plasma defaults to power-profiles-daemon. TLP is the system power manager,
  # so use TLP's compatible PPD interface instead of running both daemons.
  services.power-profiles-daemon.enable = false;
  services.tlp.pd.enable = true;
}
