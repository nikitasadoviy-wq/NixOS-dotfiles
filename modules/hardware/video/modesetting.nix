{ ... }:
{
  # Generic Mesa/Xorg modesetting driver, suitable for virtual GPUs and fallback setups.
  services.xserver.videoDrivers = [ "modesetting" ];
}
