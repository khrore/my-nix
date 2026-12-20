{ osConfig, pkgs-unstable, ... }:
let
  hasAmdGpu = builtins.elem "amdgpu" (osConfig.services.xserver.videoDrivers or [ ]);
in
{
  home.packages = with pkgs-unstable; [
    (if hasAmdGpu then btop-rocm else btop)
    yazi
    neovim
    zellij
    lazygit
    lazydocker
    basalt

    # disk
    ncdu
    bitwarden-cli
  ];
}
