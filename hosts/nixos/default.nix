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
