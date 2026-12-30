{ ... }:
{
  # Optional Plasma session for testing/troubleshooting; Hyprland stays enabled.
  services.desktopManager.plasma6.enable = true;

  # Plasma defaults to power-profiles-daemon. TLP is the system power manager,
  # so use TLP's compatible PPD interface instead of running both daemons.
  services.power-profiles-daemon.enable = false;
  services.tlp.pd.enable = true;
}
