{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  nixpkgs.config.problems.handlers."gtk+".broken = "warn";

  # Host specific configuration
  hostConfig = {
    boot = {
      enable = true;
      armSupport = true;
      supportedFilesystems = [ "ntfs" ];
    };

    user = {
      name = "rap";
      extraGroups = [
        "networkmanager"
        "wireshark"
        "i2c"
      ];
      extraOptions = {
        initialHashedPassword = "$y$j9T$DZQaaK3xGqarN8KE8qnw..$dvgiS7dso5LboGRRf0dcyct/LQUFp4J0LUo2ZRRdTr8";
      };
    };

    services = {
      printing = true;
      sound = true;
      bluetooth = true;
      opengl = true;
      podman = true;
      tailscale = true;
    };

    roles = {
      desktop = true;
      gaming.enable = true;
    };
  };

  services = {
    ollama = {
      enable = true;
      package = pkgs.ollama-rocm;
      loadModels = [
        "qwen3:8b"
        "embeddinggemma"
      ];
      environmentVariables = {
        OLLAMA_NO_CLOUD = "1";
        OLLAMA_NUM_PARALLEL = "1";
        OLLAMA_MAX_LOADED_MODELS = "1";
      };
    };

    nginx = {
      enable = true;
      virtualHosts."paperless-ollama" = {
        listen = [
          {
            addr = "192.168.42.22";
            port = 11434;
          }
        ];

        locations."~ ^/api/(chat|embed|embeddings|show|tags|version)$" = {
          proxyPass = "http://127.0.0.1:11434";
          extraConfig = ''
            allow 192.168.55.10;
            deny all;
            proxy_http_version 1.1;
            proxy_buffering off;
            proxy_read_timeout 180s;
          '';
        };

        locations."/".return = "404";
      };
    };

    udev = {
      packages = [
        pkgs.qmk-udev-rules
      ];
    };
  };

  systemd.services.nginx = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
  };

  security = {
    polkit.enable = true;
    rtkit.enable = true; # realtime-kit
    sudo.wheelNeedsPassword = false;
  };

  networking = {
    hostName = "zion";
    networkmanager.enable = true;
    firewall.interfaces.enp16s0.allowedTCPPorts = [ 11434 ];
    interfaces.enp16s0 = {
      wakeOnLan.enable = true;
    };
  };

  environment = {
    systemPackages = [
      pkgs.qt6.qtwayland
    ];

    sessionVariables = {
      WLR_NO_HARDWARE_CURSORS = "1";
      NIXOS_OZONE_WL = "1";
    };
  };

  hardware.i2c.enable = true;
}
