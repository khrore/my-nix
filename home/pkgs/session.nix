{
  lib,
  pkgs-unstable,
  mylib,
  system,
  isDisplay,
  ...
}:
let
  isLinuxDesktop = mylib.isLinux system && isDisplay;
  fileManager = pkgs-unstable.org-freedesktop-filemanager1-common;
  fileManagerLauncher = pkgs-unstable.writeShellScript "file-manager-yazi" ''
    export PATH=${
      lib.makeBinPath [
        pkgs-unstable.yazi
        pkgs-unstable.coreutils
      ]
    }:"$PATH"
    export TERMCMD=${pkgs-unstable.xdg-terminal-exec}/bin/xdg-terminal-exec
    exec ${fileManager}/share/org.freedesktop.FileManager1.common/yazi-wrapper.sh "$@"
  '';

  sessionPkgs =
    with pkgs-unstable;
    lib.optionals isLinuxDesktop [
      # Graphical session packages
      alacritty
      fastfetch
      gum
      gpu-screen-recorder
      grim
      hyprsunset
      mise
      pamixer
      polkit_gnome
      satty
      signal-desktop
      slurp
      swaybg
      wiremix
      fileManager
      v4l-utils
      catppuccin-cursors.mochaDark

      # Tools referenced by session bindings and helpers
      netcat-openbsd
      pywalfox-native
      pam_u2f
      xournalpp
    ];
in
{
  home.packages = sessionPkgs;

  services = lib.mkIf isLinuxDesktop {
    walker = {
      enable = true;
      package = pkgs-unstable.walker;
      systemd.enable = true;
    };
    swayosd = {
      enable = true;
      package = pkgs-unstable.swayosd;
    };
    mako = {
      enable = true;
      package = pkgs-unstable.mako;
    };
  };

  systemd.user.services = lib.mkIf isLinuxDesktop {
    # Order startup without Requires: Walker reconnects when NixOS restarts Elephant.
    walker.Unit = {
      After = [
        "graphical-session.target"
        "elephant.service"
      ];
      PartOf = [ "graphical-session.target" ];
    };
  };

  # Publish a dark fallback even before the first desktop palette is selected.
  dconf.settings = lib.mkIf isLinuxDesktop {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Adwaita-dark";
    };
  };
  qt = lib.mkIf isLinuxDesktop {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "Fusion";
  };

  xdg.configFile."org.freedesktop.FileManager1.common/config" = lib.mkIf isLinuxDesktop {
    text = "cmd=${fileManagerLauncher}\n";
  };

  # Prefer Yazi over other activatable file managers for browser "Show in folder".
  xdg.dataFile."dbus-1/services/org.freedesktop.FileManager1.service" = lib.mkIf isLinuxDesktop {
    source = "${fileManager}/share/dbus-1/services/org.freedesktop.FileManager1.service";
  };
}
