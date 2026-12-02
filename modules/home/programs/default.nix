{ pkgs, ... }:
{
  home.packages = builtins.attrValues {
    inherit (pkgs)
      # Audio
      spek
      vlc

      # Image tools
      loupe

      # Screenshot / Recording
      wf-recorder
      satty
      grim
      slurp

      # Tools
      nwg-displays
      nwg-look
      gparted
      gnome-disk-utility
      socat

      # Explorer
      thunar

      # Note taking
      obsidian

      # Keyboard
      zmk-studio
      ;
  };
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/png" = "org.gnome.Loupe.desktop";
      "image/jpeg" = "org.gnome.Loupe.desktop";
      "image/webp" = "org.gnome.Loupe.desktop";
      "image/gif" = "org.gnome.Loupe.desktop";
    };
  };
}
