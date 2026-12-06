{ host, ... }:
let
  inherit (import ../../../../../hosts/${host}/variables.nix) hyprlockWallpaper theme;
  accent = if theme == "gruvbox" then "rgb(131, 165, 152)" else "rgb(198, 160, 246)";
  base = if theme == "gruvbox" then "rgb(40, 40, 40)" else "rgb(36, 39, 58)";
  fail = if theme == "gruvbox" then "rgb(251, 73, 52)" else "rgb(237, 135, 150)";
in
{
  home-manager.sharedModules = [
    (_: {
      programs.hyprlock = {
        enable = true;
        settings = {
          general = {
            hide_cursor = true;
          };

          background = [
            {
              monitor = "";
              color = base;
              path = "${../../../../themes/wallpapers/${hyprlockWallpaper}}";

              new_optimizations = true;
              blur_size = 3;
              blur_passes = 2;
              noise = 0.0117;
              contrast = 1.000;
              brightness = 1.0000;
              vibrancy = 0.2100;
              vibrancy_darkness = 0.0;
            }
          ];

          input-field = [
            {
              monitor = "";
              size = "250, 50";
              outline_thickness = 3;
              outer_color = accent;
              inner_color = base;
              font_color = accent;
              fail_color = fail;
              fail_text = "<i>$FAIL <b>($ATTEMPTS)</b></i>";
              fail_transition = 300;
              fade_on_empty = false;
              placeholder_text = "Password...";
              dots_size = 0.2;
              dots_spacing = 0.64;
              dots_center = true;
              position = "0, 140";
              halign = "center";
              valign = "bottom";
            }
          ];

          label = [
            {
              monitor = "";
              # text = "cmd[update:1000] echo \"<b><big> $(date +\"%H:%M:%S\") </big></b>\"";
              text = "$TIME";
              font_size = 64;
              color = accent;
              position = "0, 16";
              valign = "center";
              halign = "center";
            }
            {
              monitor = "";
              text = "Hello <span text_transform=\"capitalize\" size=\"larger\">$USER!</span>";
              color = accent;
              font_size = 20;
              position = "0, 100";
              halign = "center";
              valign = "center";
            }
            {
              monitor = "";
              text = "Current Layout : $LAYOUT";
              color = accent;
              font_size = 14;
              position = "0, 20";
              halign = "center";
              valign = "bottom";
            }
            /*
                 {
                monitor = "";
                text = "Enter your password to unlock.";
                color = accent;
                font_size = 14;
                position = "0, 60";
                halign = "center";
                valign = "bottom";
              }
            */
          ];
        };
      };
    })
  ];
}
