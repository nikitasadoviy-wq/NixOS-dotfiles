{ ... }:
{
  home-manager.sharedModules = [
    (_: {
      programs.ghostty.enable = true;
    })
  ];
}
