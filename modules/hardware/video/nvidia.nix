{
  lib,
  pkgs,
  config,
  ...
}:
let
  driverVars = import ./profiles/nvidia/variables.nix;
in
{
  # Keep the AMD iGPU as the default renderer and use NVIDIA only for
  # applications explicitly launched through `nvidia-offload`.
  services.xserver.videoDrivers = [ "nvidia" ];

  boot.kernelParams = lib.optionals (lib.elem "nvidia" config.services.xserver.videoDrivers) [
    "nvidia-drm.modeset=1"
    "nvidia_drm.fbdev=1"

    "nvidia.NVreg_RegistryDwords=RmEnableAggressiveVblank=1" # Experimental: reduce latency
  ];

  hardware = {
    nvidia = {
      open = false;
      # nvidiaPersistenced = true;
      nvidiaSettings = false;
      powerManagement.enable = true; # Preserve VRAM across suspend/resume
      modesetting.enable = true;

      package = config.boot.kernelPackages.nvidiaPackages.${driverVars.channel};

      prime = {
        # Lenovo IdeaPad Gaming 3 15ACH6:
        # AMD Cezanne iGPU = 0000:06:00.0
        # NVIDIA RTX 2050 = 0000:01:00.0
        # NixOS PRIME Bus IDs use PCI:bus@domain:device:function.
        amdgpuBusId = "PCI:6@0:0:0";
        nvidiaBusId = "PCI:1@0:0:0";

        offload = {
          enable = true;
          enableOffloadCmd = true;
        };
      };
    };

    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        nvidia-vaapi-driver
        libva-vdpau-driver
        libvdpau-va-gl
      ];
    };
  };

  nixpkgs.config = {
    nvidia.acceptLicense = true;
    allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "cudatoolkit"
        "nvidia-persistenced"
        "nvidia-settings"
        "nvidia-x11"
      ];
  };
}
