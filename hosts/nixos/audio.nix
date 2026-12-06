{
  pkgs,
  pkgs-unstable,
  username,
  ...
}:

let
  ardour = pkgs-unstable.ardour;
  ardourCommand = ardour.meta.mainProgram;
  ardourLauncher = pkgs.runCommand "${ardourCommand}.desktop" { } ''
    substitute "${ardour}/share/applications/${ardourCommand}.desktop" "$out" \
      --replace-fail $'\nExec=${ardourCommand}' \
        $'\nExec=${pkgs.pipewire.jack}/bin/pw-jack ${ardour}/bin/${ardourCommand}' \
      --replace-quiet ';AudioEditing;' ';X-AudioEditing;'
  '';
in
{
  environment.systemPackages = [
    pkgs.pipewire.jack
    pkgs.guitarix
  ];

  users.users.${username}.extraGroups = [ "pipewire" ];

  home-manager.users.${username}.xdg.dataFile."applications/${ardourCommand}.desktop".source =
    ardourLauncher;
}
