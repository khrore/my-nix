{
  lib,
  pkgs,
  mylib,
  system,
  isDisplay,
  ...
}:
lib.mkIf isDisplay {
  home.file."Library/Application Support/Chromium/Chromium Initial Preferences" =
    lib.mkIf (mylib.isDarwin system) {
      source = ../chromium-initial-preferences.json;
    };

  programs.chromium = {
    enable = true;
    package = null;
    # Ungoogled Chromium can read local CRXs without contacting the Web Store updater.
    extensions = [
      {
        id = "fkgkibajhfbepljeaefdnfnegdcjomkh"; # uBlock Origin (GitHub CRX)
        version = "1.77.4";
        crxPath = (pkgs.fetchurl {
          url = "https://github.com/gorhill/uBlock/releases/download/1.77.4/uBlock0_1.77.4.chromium.crx";
          hash = "sha256-phk1s9Q7tsrmc6rbHz7SWia23Porh117L8l9ja/iyAc=";
        }).outPath;
      }
      {
        id = "nngceckbapebfimnlniiiahkandclblb"; # Bitwarden Password Manager
        version = "2026.11.0";
        crxPath = (pkgs.fetchurl {
          url = "https://clients2.googleusercontent.com/crx/blobs/ARGaeZJHvbuMnV5Tdhfis6hgmKl4rkjNL3Zj1QvL7s6D6WxD0FSi9gXd6M2iBsFzzISI9y_YFedsgzpr-X6r4JEpuTI9f4SmBUKjNle5mJvoxA0IPc3pf2C6hO4UqksPACknAMZSmuX5FiKPhkwkrRiG45N2-_zY100xXw/NNGCECKBAPEBFIMNLNIIIAHKANDCLBLB_2026_11_0_0.crx";
          hash = "sha256-W7/EQcarOCqGd7EzrqP8P/K67XzP5usbFhcbQpiTc/I=";
        }).outPath;
      }
      {
        id = "ocaahdebbfolfmndjeplogmgcagdmblk"; # Chromium Web Store
        version = "1.5.5.4";
        crxPath = (pkgs.fetchurl {
          url = "https://github.com/NeverDecaf/chromium-web-store/releases/download/v1.5.5.4/Chromium.Web.Store.crx";
          hash = "sha256-Y8B1tKJbEa8sU22tGRlG6NlUf5LVtsJXss5BONKZbzI=";
        }).outPath;
      }
    ];
  };
}
