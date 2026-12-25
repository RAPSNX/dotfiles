{ lib }:
{
  mkOpt = type: description: lib.mkOption { inherit type description; };

  mkOpt' =
    type: default: description:
    lib.mkOption { inherit type default description; };

  desktopFonts = pkgs: {
    packages = builtins.attrValues {
      inherit (pkgs) dejavu_fonts joypixels;
      inherit (pkgs.nerd-fonts) caskaydia-cove fira-code jetbrains-mono;
    };

    defaultFonts = {
      emoji = [ "JoyPixels" ];
      monospace = [ "DejaVu Sans Mono" ];
      sansSerif = [ "DejaVu Sans" ];
      serif = [ "DejaVu Serif" ];
    };
  };
}
