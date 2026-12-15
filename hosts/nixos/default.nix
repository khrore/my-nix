{ lib, ... }:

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

  # Override the generated hardware profile while keeping nvidiaPackages.latest.
  hardware.nvidia.open = lib.mkForce false;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
