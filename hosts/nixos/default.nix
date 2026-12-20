{
  config,
  lib,
  pkgs,
  pkgs-kernel,
  ...
}:
{
  imports = [
    ../common/default.nix
    ./audio.nix
    ./disko.nix
    ./hardware-configuration.nix
    ./nixpkgs-config.nix
    ./streaming.nix
    ./zapret.nix
  ];

  boot.kernelPackages = pkgs.linuxPackagesFor pkgs-kernel.linux_latest;
  # On 7.3, add HDMI 2.1 FRL (0x400) to AMDGPU's default mask (0x2). 7.4 enables it by default.
  boot.kernelParams = lib.optional (
    lib.versions.majorMinor config.boot.kernelPackages.kernel.version == "7.3"
  ) "amdgpu.dcfeaturemask=0x402";

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # Add AMDGPU alongside the generated NVIDIA driver for the RX 9070 XT swap.
  services.xserver.videoDrivers = [ "amdgpu" ];
  hardware.graphics.enable32Bit = true;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
