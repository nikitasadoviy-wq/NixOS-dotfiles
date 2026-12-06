{ ... }:
{
  # Use the generic Xorg modesetting driver with the VM's virtual DRM device.
  services.xserver.videoDrivers = [ "modesetting" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
