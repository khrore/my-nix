{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  username,
  ...
}:
{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  # Hyprlock also enables PAM and Hypridle.
  programs.hyprlock = {
    enable = true;
    package = pkgs-unstable.hyprlock;
  };
  services.hypridle.package = pkgs-unstable.hypridle;

  programs.waybar = {
    enable = true;
    package = pkgs-unstable.waybar;
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      settings.globalOptions."Behavior/DisabledAddons"."0" = "notificationitem";
    };
  };

  xdg.terminal-exec = {
    enable = true;
    package = pkgs-unstable.xdg-terminal-exec;
  };

  services.elephant = {
    enable = true;
    package = pkgs-unstable.elephant;
  };

  systemd.user.services = {
    # Inherit UWSM's PATH for lock-screen, Waybar actions and application launches.
    # Hypridle also adds an explicit path beyond the NixOS service default.
    hypridle.path = lib.mkForce [ ];
    waybar = {
      enableDefaultPath = false;
      after = [ "hypridle.service" ];
      # The upstream unit uses a bare `kill`, outside systemd's executable search path.
      serviceConfig.ExecReload = [
        ""
        "${pkgs.coreutils}/bin/kill -USR2 $MAINPID"
      ];
    };
    elephant = {
      enableDefaultPath = false;
      # Elephant watches the old directories when Nix swaps the profile symlinks.
      restartTriggers = [ config.system.path ] ++ config.users.users.${username}.packages;
    };
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
}
