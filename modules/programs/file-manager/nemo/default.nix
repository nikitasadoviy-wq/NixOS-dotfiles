{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    nemo
    file-roller
  ];

  home-manager.sharedModules = [
    (_: {
      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "inode/directory" = [ "nemo.desktop" ];
        };
      };
    })
  ];
}
