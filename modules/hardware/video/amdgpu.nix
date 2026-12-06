{ pkgs, ... }:
let
  driverVars = import ./profiles/amdgpu/variables.nix;
in

{
  services.xserver = {
    # enable = true;  # Already enabled in display manager
    videoDrivers = [ "amdgpu" ];
  };
  environment.systemPackages = pkgs.lib.optionals driverVars.installAmdSmi [ pkgs.rocmPackages.amdsmi ];
  hardware.amdgpu = {
    opencl.enable = driverVars.enableOpenCL;
  };
}
