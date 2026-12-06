{ pkgs, ... }:

{
  imports = [
    ../common/default.nix
    ./disko.nix
    ./hardware-configuration.nix
    ./nixpkgs-config.nix
    ./streaming.nix
    ./zapret.nix
  ];

  environment.systemPackages = [ pkgs.pipewire.jack ];

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
