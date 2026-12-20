{
  mylib,
  username,
  pkgs-unstable,
  system,
  inputs,
  stateVersion,
  isDisplay,
  ...
}:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    extraSpecialArgs = {
      inherit
        pkgs-unstable
        inputs
        username
        mylib
        system
        isDisplay
        ;
    };

    users.${username} = {
      home = {
        inherit stateVersion;
        inherit username;
        homeDirectory = if mylib.isDarwin system then "/Users/${username}" else "/home/${username}";
      };

      imports = mylib.scanPaths ./pkgs ++ [
        ./link-dotfiles.nix
      ];

      programs.home-manager.enable = true;
    };
  };
}
