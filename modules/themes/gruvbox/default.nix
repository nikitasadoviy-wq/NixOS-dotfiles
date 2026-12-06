{ pkgs, ... }:
{
  home-manager.sharedModules = [
    (_: {
      home.packages = [ pkgs.gruvbox-dark-gtk ];

      gtk = {
        enable = true;
        gtk2.force = true;
        theme = {
          name = "gruvbox-dark";
          package = pkgs.gruvbox-dark-gtk;
        };
        iconTheme = {
          name = "Papirus-Dark";
          package = pkgs.papirus-icon-theme;
        };
        gtk3.extraConfig = {
          "gtk-application-prefer-dark-theme" = "1";
        };
        gtk4.extraConfig = {
          "gtk-application-prefer-dark-theme" = "1";
        };
      };

      qt = {
        enable = true;
        platformTheme.name = "gtk3";
      };

      home.sessionVariables = {
        ADW_COLOR_SCHEME = "prefer-dark";
      };

      dconf.settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };

      home.pointerCursor = {
        enable = true;
        gtk.enable = true;
        x11.enable = true;
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };
    })
  ];
}
