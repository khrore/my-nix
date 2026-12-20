{ pkgs-unstable, ... }:
{
  home.packages = with pkgs-unstable; [
    btop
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
