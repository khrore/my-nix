# Headless Secret Service (org.freedesktop.secrets) for apps that keep keys in
# the system keyring, e.g. Delta's settings key. There is no display in the
# OrbStack VM, so gnome-keyring can't prompt to create or unlock a keyring;
# instead it is unlocked at user-session start with a random password that is
# generated once and stored next to it (readable only by the user).
{ pkgs, ... }:

let
  start = pkgs.writeShellScript "gnome-keyring-headless" ''
    set -euo pipefail
    pass_file="$1"
    if [ ! -s "$pass_file" ]; then
      mkdir -p "$(dirname "$pass_file")"
      (umask 077; head -c 32 /dev/urandom | base64 -w0 > "$pass_file")
    fi
    exec ${pkgs.gnome-keyring}/bin/gnome-keyring-daemon \
      --unlock --foreground --components=secrets < "$pass_file"
  '';
in
{
  systemd.user.services.gnome-keyring-headless = {
    description = "Headless gnome-keyring Secret Service";
    wantedBy = [ "default.target" ];
    path = [ pkgs.coreutils ];
    serviceConfig = {
      ExecStart = "${start} %h/.local/state/gnome-keyring/unlock-password";
      Restart = "on-failure";
    };
  };

  # `secret-tool` for checking the keyring by hand.
  environment.systemPackages = [ pkgs.libsecret ];
}
