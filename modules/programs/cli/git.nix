{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    git
    openssh
  ];

  environment.etc."gitconfig".text = ''
    [init]
      defaultBranch = master
    [pull]
      ff = only
    [push]
      autoSetupRemote = true
    [url "git@github.com:"]
      insteadOf = https://github.com/
  '';

  programs.ssh = {
    startAgent = true;
    extraConfig = ''
      Host github.com
        HostName github.com
        User git
        AddKeysToAgent yes
        IdentityFile ~/.ssh/id_ed25519
        IdentitiesOnly yes
    '';
  };
}
