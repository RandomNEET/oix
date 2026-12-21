{
  lib,
  pkgs,
  meta,
  ...
}:
let
  username = "howl";
  syncDir = "/home/syncer/sync";
in
{
  oix = {
    hardware = {
      gpu = "nvidia";
    };
    appearance = {
      themes = {
        list = [ "catppuccin-mocha" ];
        polarity = "dark";
      };
    };
  };

  services = {
    cron = {
      enable = true;
    };
    getty = {
      autologinUser = username;
      autologinOnce = true;
    };
    openssh = {
      authorizedKeysFiles = [ "/run/secrets/ssh/%u@${meta.hostname}" ];
      extraConfig = ''
        Match User syncer
          DisableForwarding yes
          PermitTTY no
          ForceCommand ${pkgs.rrsync}/bin/rrsync ${syncDir}
        Match all
      '';
    };
    tailscale = {
      authKeyFile = "/run/secrets/tailscale";
      extraSetFlags = [ "--accept-dns=false" ];
    };
    xray = {
      settingsFile = "/run/secrets/xray";
    };
  };
  systemd = {
    tmpfiles.rules = [ "d ${syncDir} 0755 syncer syncer -" ];
    services = {
      xray = {
        after = [
          "sops-nix.service"
          "docker.service"
        ];
      };
      docker = {
        serviceConfig = {
          Environment = [
            "http_proxy=http://127.0.0.1:9998"
            "https_proxy=http://127.0.0.1:9998"
          ];
        };
      };
      mpd = {
        after = [
          "mnt-smb.mount"
        ];
        requires = [
          "mnt-smb.mount"
        ];
      };
    };
  };
  environment = {
    systemPackages = with pkgs; [ ntfs3g ];
  };

  users = {
    users = {
      root = {
        hashedPasswordFile = "/run/secrets-for-users/users/root/password";
      };
      "${username}" = {
        hashedPasswordFile = "/run/secrets-for-users/users/${username}/password";
        isNormalUser = true;
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
          "libvirtd"
          "docker"
        ];
        shell = pkgs.zsh;
      };
      syncer = {
        isNormalUser = true;
        group = "syncer";
        homeMode = "0700";
        packages = [ pkgs.rsync ];
      };
    };
    groups = {
      syncer = { };
    };
  };
  networking = {
    firewall = {
      enable = true;
      allowedTCPPorts = [
        6600 # mpd
        8000 # mpd http stream
        9997 # xray
        10090 # watchtower
        10225 # peerbanhelper
        10230 # anirss
      ];
    };
    hostName = meta.hostname;
  };
  nix = {
    optimise = {
      # 避免定时硬链接替换导致 MicroVM virtiofs 句柄失效
      automatic = lib.mkForce false;
    };
    settings = {
      allowed-users = [ username ];
      auto-optimise-store = true;
    };
  };
  boot = {
    kernelPackages = pkgs.linuxPackages;
    tmp.useTmpfs = true;
  };

  sops = {
    secrets = {
      "users/root/password" = {
        sopsFile = ./secrets.yaml;
        neededForUsers = true;
      };
      "users/${username}/password" = {
        sopsFile = ./secrets.yaml;
        neededForUsers = true;
      };
      "ssh/${username}@${meta.hostname}" = {
        sopsFile = ./secrets.yaml;
        owner = username;
      };
      "ssh/syncer@${meta.hostname}" = {
        sopsFile = ./secrets.yaml;
        owner = "syncer";
      };
      xray.sopsFile = ./secrets.yaml;
      tailscale.sopsFile = ./secrets.yaml;
    };
  };
}
