{ host, ... }:
let
  theme = (import ../../../../hosts/${host}/variables.nix).theme;
in
{
  home-manager.sharedModules = [
    (_: {
      programs.superfile = {
        enable = true;
        firstUseCheck = false;
        settings = {
          theme = if theme == "gruvbox" then "gruvbox" else "catppuccin-mocha";
          nerdfont = true;
        };
      };
    })
  ];
}
