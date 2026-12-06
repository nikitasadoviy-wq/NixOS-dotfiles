{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    nemo
    file-roller
  ];

  services.gvfs.enable = true;
  services.tumbler.enable = true;
}
