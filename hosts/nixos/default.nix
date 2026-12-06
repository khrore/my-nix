{
  pkgs,
  username,
  ...
}:

let
  ardour = pkgs.ardour;
  ardourCommand = ardour.meta.mainProgram;
  ardourLauncher = pkgs.runCommand "${ardourCommand}.desktop" { } ''
    substitute "${ardour}/share/applications/${ardourCommand}.desktop" "$out" \
      --replace-fail $'\nExec=${ardourCommand}' \
        $'\nExec=${pkgs.pipewire.jack}/bin/pw-jack ${ardour}/bin/${ardourCommand}' \
      --replace-quiet ';AudioEditing;' ';X-AudioEditing;'
  '';
in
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

  home-manager.users.${username} = {
    home.packages = [ ardour ];
    xdg.dataFile."applications/${ardourCommand}.desktop".source = ardourLauncher;
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
