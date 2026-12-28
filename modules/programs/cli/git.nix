{ pkgs, ... }:
{
  programs.git = {
    enable = true;
    config = {
      init.defaultBranch = "master";
      pull.ff = "only";
      push.autoSetupRemote = true;
      core.sshCommand = "ssh";
    };
  };

  programs.ssh.startAgent = true;

  environment.systemPackages = with pkgs; [
    git
    openssh
  ];

  environment.etc."ssh/ssh_config.d/10-github.conf".text = ''
    Host github.com
      HostName github.com
      User git
      AddKeysToAgent yes
      IdentityFile ~/.ssh/id_ed25519
      IdentitiesOnly yes
  '';
}
