# Make the macOS host's proxy (127.0.0.1:10808 on the Mac) reachable at the
# same address inside this VM, so account-wide proxy settings such as
# socks5://127.0.0.1:10808 (e.g. Delta) work here unchanged.
{ pkgs, ... }:

let
  port = 10808;
in
{
  systemd.services.host-proxy-forward = {
    description = "Forward 127.0.0.1:${toString port} to the macOS host proxy";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.socat}/bin/socat TCP-LISTEN:${toString port},bind=127.0.0.1,fork,reuseaddr TCP:host.orb.internal:${toString port}";
      Restart = "always";
      RestartSec = 2;
      DynamicUser = true;
    };
  };
}
