{ lib, inputs, host, ... }:
let
  inherit (import ../../hosts/${host}/variables.nix) games;
in
{
  imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];
  services = {
    flatpak = {
      enable = true;

      remotes = lib.optionals games [
        {
          name = "cordial";
          location = "https://luohoa97.github.io/cordial/cordial.flatpakrepo";
        }
      ];

      # List the Flatpak applications you want to install
      # Use the official Flatpak application ID (e.g., from flathub.org)
      packages = [
        "com.github.tchx84.Flatseal" # Manage flatpak permissions - should always have this
        "io.github.flattool.Warehouse" # Manage flatpaks, clean data, remove flatpaks and deps
      ] ++ lib.optionals games [
        {
          appId = "io.github.luohoa97.Cordial";
          origin = "cordial";
        }
      ];

      # Optional: Automatically update Flatpaks when you run nixos-rebuild switch
      update.onActivation = true;
    };
  };
}
