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

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
