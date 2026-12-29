{
  lib,
  inputs,
  pkgs-unstable,
  mylib,
  system,
  isDisplay,
  ...
}:
let
  # Linux-specific GUI packages
  linuxPkgs =
    with pkgs-unstable;
    lib.optionals (mylib.isLinux system && isDisplay) [
      # Wayland/Hyprland tools (Linux only)
      rofi
      wlogout
      hyprpaper
      hyprpicker
      hyprshot
      clipse

      # Other
      ghostty
      zed-editor
      obs-studio
      imv

      # Browser
      ungoogled-chromium
      qbittorrent
      vesktop
      telegram-desktop

      # Music
      ardour
    ];

  linuxFlakePkgs = lib.optionals (mylib.isLinux system && isDisplay) [
    inputs.codex-desktop-linux.packages."${system}".default
    inputs.zen-browser.packages.${pkgs-unstable.stdenv.hostPlatform.system}.default
  ];

  # Cross-platform GUI packages
  sharedPkgs =
    with pkgs-unstable;
    lib.optionals isDisplay [
      # Terminals
      kitty

      # Applications
      obsidian
      inputs.learnharness.packages.${system}.default
      spotify
      mpv-unwrapped
      mupdf

      bitwarden-desktop

      # DB
      dbeaver-bin
      bruno
      plantuml

      sioyek
      thunderbird
      libreoffice
    ];
in
{
  home.packages = sharedPkgs ++ linuxPkgs ++ linuxFlakePkgs;
}
