{
  config,
  pkgs-unstable,
  username,
  ...
}:
{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  services.elephant = {
    enable = true;
    package = pkgs-unstable.elephant;
  };

  systemd.user.services.elephant = {
    # Use the session PATH for launching applications and clipboard helpers.
    enableDefaultPath = false;
    # Elephant watches the old directories when Nix swaps the profile symlinks.
    restartTriggers = [ config.system.path ] ++ config.users.users.${username}.packages;
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
}
