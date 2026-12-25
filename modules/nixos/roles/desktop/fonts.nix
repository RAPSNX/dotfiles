{
  lib,
  config,
  mylib,
  pkgs,
  ...
}:
let
  cfg = config.hostConfig.roles.desktop;
  desktopFonts = mylib.desktopFonts pkgs;
in
{
  config = lib.mkIf cfg {
    nixpkgs.config.joypixels.acceptLicense = true;
    fonts = {
      enableDefaultPackages = false;
      fontDir.enable = true;
      inherit (desktopFonts) packages;

      fontconfig = {
        antialias = true;
        enable = true;
        hinting = {
          autohint = true;
          enable = true;
          style = "slight";
        };
        subpixel = {
          rgba = "rgb";
          lcdfilter = "light";
        };
        inherit (desktopFonts) defaultFonts;
      };
    };
  };
}
