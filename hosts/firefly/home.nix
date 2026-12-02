{
  lib,
  config,
  pkgs,
  ...
}:
let
  devboxProxy = pkgs.writeShellScriptBin "devbox-proxy_" ''
    (
      up() { ${lib.getExe pkgs.bash} -c ': </dev/tcp/127.0.0.1/"$1"' -- "$1" 2>/dev/null; }
      up 1080 || ssh -fN jump
      up 8118 || (setsid gost -L http://127.0.0.1:8118 -F socks5://127.0.0.1:1080 >/dev/null 2>&1 &)
    )

    export HTTP_PROXY=http://127.0.0.1:8118 HTTPS_PROXY=http://127.0.0.1:8118
    echo "exit IP: $(curl -sS -m 10 --retry 3 --retry-connrefused --retry-delay 1 -x "$HTTPS_PROXY" https://ifconfig.schwarz)"
  '';
in
{
  home = {
    username = "raphaelgroemmer";
    homeDirectory = lib.mkDefault "/home/${config.home.username}";
    stateVersion = lib.mkDefault "22.05";
  };

  roles = {
    work = true;
    email = "raphael.groemmer@digits.schwarz";

    apparmor-gen = [
      config.programs.chromium.finalPackage
      pkgs.loupe
      pkgs.obsidian
    ];

    desktop = {
      noctalia = {
        enable = true;
        systemLoad.enable = true;
        externalLockCommand = "/usr/bin/swaylock --daemonize";
        polkitAgent = false;
      };

      hyprland = {
        enable = true;
        autostart = [
          "sleep 3 && mumble"
          "firefox"
          "chromium"
        ];
      };
    };

    cli = {
      zsh.zshrc = ''
        [ -n "$GCTL_SESSION_ID" ] || [ -n "$TERM_SESSION_ID" ] || export GCTL_SESSION_ID="$(< /proc/sys/kernel/random/uuid)"
        GCTL_CACHE="''${XDG_CACHE_HOME:-$HOME/.cache}/gardenctl/completion.zsh"
        if [ ! -f "$GCTL_CACHE" ]; then
          mkdir -p "''${GCTL_CACHE%/*}"
          gardenctl completion zsh > "$GCTL_CACHE" 2>/dev/null
        fi
        [ -f "$GCTL_CACHE" ] && source "$GCTL_CACHE"
        eval $(gardenctl kubectl-env zsh)
      '';
    };
  };

  programs.zsh.shellAliases.devbox-proxy = "source ${lib.getExe devboxProxy}";

  services.hypridle = {
    enable = true;
    systemdTarget = "hyprland-session.target";
    settings.general = {
      lock_cmd = config.roles.desktop.noctalia.externalLockCommand;
      inhibit_sleep = 0;
    };
  };

  home.packages = builtins.attrValues {
    inherit (pkgs)
      stackit-cli
      openstackclient
      grafana-loki
      vault-bin
      brightnessctl
      gcc
      hyprpolkitagent
      ;

    inherit (pkgs.prometheus)
      cli
      ;

    inherit (pkgs.mypkgs)
      gardenctl
      gardenlogin
      ;
  };

  systemd.user.services.hyprpolkitagent = {
    Unit = {
      Description = "Polkit authentication agent";
      PartOf = [ "hyprland-session.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = "${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent";
      Restart = "on-failure";
    };

    Install.WantedBy = [ "hyprland-session.target" ];
  };

  xdg = {
    configFile = {
      # Use Noctalia's network controls in Hyprland and keep Ubuntu's KDE/GNOME exclusions.
      "autostart/nm-applet.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=NetworkManager Applet
        Comment=Manage your network connections
        Icon=nm-device-wireless
        Exec=nm-applet
        Terminal=false
        NoDisplay=true
        NotShowIn=KDE;GNOME;Hyprland;
        X-GNOME-UsesNotifications=true
        X-Ubuntu-Gettext-Domain=nm-applet
      '';

      # Keep Blueman available in GNOME and use Noctalia's Bluetooth controls in Hyprland.
      "autostart/blueman.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=Blueman Applet
        Exec=blueman-applet
        NotShowIn=Hyprland;
      '';

      # Keep Ubuntu's update notifier in GNOME and suppress it in Hyprland.
      "autostart/update-notifier.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=Update Notifier
        Icon=update-notifier
        Exec=update-notifier
        Terminal=false
        NoDisplay=true
        NotShowIn=KDE;Hyprland;
        X-GNOME-Autostart-Delay=60
        X-Ubuntu-Gettext-Domain=update-notifier
      '';
    };

    # Give Ubuntu's GDM a session entry for Home Manager's start-hyprland wrapper.
    dataFile."wayland-sessions/hyprland-nix.desktop".text = ''
      [Desktop Entry]
      Name=Hyprland (Nix)
      Comment=Hyprland with Nix-managed runtime libraries
      Exec=/home/raphaelgroemmer/.nix-profile/bin/start-hyprland
      Type=Application
      DesktopNames=Hyprland
      Keywords=tiling;wayland;compositor;
    '';
  };

  targets.genericLinux = {
    enable = true;
    gpu.enable = true;
  };
}
