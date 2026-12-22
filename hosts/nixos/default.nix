{
  config,
  lib,
  pkgs,
  pkgs-kernel,
  username,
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
    ./gaming.nix
  ];

  # Leave room for the next kernel and initrd on the 256 MiB EFI partition.
  boot.loader.systemd-boot.configurationLimit = 4;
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

  # Replace the old NVIDIA driver list in the generated hardware configuration.
  services.xserver.videoDrivers = lib.mkForce [ "amdgpu" ];
  hardware.graphics.enable32Bit = true;

  # Expose only AMD display buses to the active seat, not every I²C device.
  boot.kernelModules = [ "i2c-dev" ];
  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/70-monitor-ddc.rules" ''
      SUBSYSTEM=="i2c-dev", ATTRS{name}=="AMDGPU DM i2c hw bus *|AMDGPU DM aux hw bus *", TAG+="uaccess"
    '')
  ];

  environment.systemPackages = with pkgs; [
    amdgpu_top
    ddcutil
    mangohud
  ];
  programs.gamemode.enable = true;
  users.users.${username}.extraGroups = [ "gamemode" ];

  # Let Hyprland map each video's source colorspace to the current display mode.
  environment.etc."mpv/mpv.conf".text = ''
    vo=gpu-next
    gpu-context=waylandvk
    hwdec=auto
    target-colorspace-hint=yes
    target-colorspace-hint-mode=source
  '';

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
