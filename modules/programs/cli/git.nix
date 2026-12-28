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

  programs.ssh.startAgent = true;

  environment.etc."ssh/ssh_config.d/10-github.conf".text = ''
    Host github.com
      HostName github.com
      User git
      AddKeysToAgent yes
      IdentityFile ~/.ssh/id_rsa
      IdentitiesOnly yes
  '';
}
