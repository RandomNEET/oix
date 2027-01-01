{
  inputs,
  lib,
  options,
  pkgs,
  mylib,
  meta,
  moshRange,
  ...
}:
{
  imports = [
    ../../../../modules/network/ssh/os.nix

    ../../../../modules/shell/zsh
    ../../../../modules/shell/starship
    ../../../../modules/shell/tmux
    ../../../../modules/shell/zoxide
    ../../../../modules/shell/fzf
    ../../../../modules/shell/ripgrep
    ../../../../modules/shell/fd
    ../../../../modules/shell/eza
    ../../../../modules/shell/bat
    ../../../../modules/shell/jq

    ../../../../modules/development

    ../../../../modules/editor/nixvim
    ../../../../modules/editor/helix

    ../../../../modules/file-manager/yazi

    ../../../../modules/ai/antigravity-cli
    ../../../../modules/ai/claude-code
    ../../../../modules/ai/codex
    ../../../../modules/ai/opencode
    ../../../../modules/ai/pi-coding-agent

    ../../../../modules/extras/herdr

    ../../../../modules/appearance/themes
  ];

  oix = {
    appearance = {
      themes = {
        list = [ "catppuccin-mocha" ];
        polarity = "dark";
      };
    };
  };

  programs = {
    zsh = {
      enable = true;
    };
    mosh = {
      enable = true;
      openFirewall = false;
      withUtempter = true;
    };
  };
  services = {
    openssh = {
      authorizedKeysFiles = [ "/run/host-ssh/authorized_keys" ];
      hostKeys = map (
        key:
        key
        // {
          path = "/var/lib/ssh/${builtins.baseNameOf key.path}";
        }
      ) options.services.openssh.hostKeys.default;
    };
    getty = {
      autologinUser = "root";
    };
  };
  systemd = {
    network = {
      enable = true;
      networks = {
        "20-agent" = {
          matchConfig = {
            MACAddress = "02:00:00:00:00:01";
          };
          networkConfig = {
            DHCP = "ipv4";
          };
        };
      };
    };
  };
  environment = {
    systemPackages = with pkgs; [
      curl
      wget
      gcc
      gnumake
      unzip
    ];
  };

  users = {
    mutableUsers = false;
    # Load authorized keys from a read-only host share at runtime
    allowNoPasswordLogin = true;
    users = {
      howl = {
        isNormalUser = true;
        linger = true;
        uid = 1000;
        extraGroups = [ "wheel" ];
        shell = pkgs.zsh;
      };
    };
  };
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs mylib meta; };
    users = {
      howl = import ./home.nix;
    };
  };
  networking = {
    hostName = meta.hostname;
    proxy = {
      # Reach the host loopback proxy through QEMU user networking
      default = "http://10.0.2.2:9998";
      noProxy = "localhost,127.0.0.1,::1,10.0.2.2";
    };
    firewall = {
      enable = true;
      allowedUDPPortRanges = [ moshRange ];
    };
    useDHCP = false;
  };
  security = {
    sudo = {
      wheelNeedsPassword = false;
    };
  };
  nixpkgs = {
    overlays = import ../../../../overlays { inherit inputs mylib; };
    config = {
      allowUnfree = true;
    };
  };
  nix = {
    gc = {
      automatic = true;
      dates = "daily";
    };
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
    };
  };
  fileSystems = {
    "/home" = {
      neededForBoot = true;
    };
    "/nix" = {
      neededForBoot = true;
    };
  };
  boot = {
    kernelParams = [ "console=ttyS0" ];
  };
  system = {
    stateVersion = meta.stateVersion;
  };

  microvm = {
    vcpu = 4;
    mem = 8192;
    volumes = [
      {
        image = "home.img";
        mountPoint = "/home";
        size = 65536;
      }
      {
        image = "nix.img";
        mountPoint = "/nix";
        size = 32768;
      }
      {
        image = "var.img";
        mountPoint = "/var";
        size = 8192;
      }
    ];
    # Restrict external access to LAN and Tailscale in the host firewall
    forwardPorts = [
      {
        from = "host";
        host = {
          address = "0.0.0.0";
          port = 2200;
        };
        guest = {
          port = 22;
        };
      }
    ]
    ++ map (port: {
      from = "host";
      proto = "udp";
      host = {
        address = "0.0.0.0";
        inherit port;
      };
      guest = {
        inherit port;
      };
    }) (lib.range moshRange.from moshRange.to);
    shares = [
      {
        proto = "virtiofs";
        tag = "ro-store";
        source = "/nix/store";
        mountPoint = "/nix/.ro-store";
        readOnly = true;
      }
      {
        proto = "virtiofs";
        tag = "ssh-keys";
        source = "/run/voile-agent-ssh";
        mountPoint = "/run/host-ssh";
        readOnly = true;
      }
    ];
    writableStoreOverlay = "/nix/.rw-store";
    hypervisor = "qemu";
    interfaces = [
      {
        type = "user";
        id = "agent";
        mac = "02:00:00:00:00:01";
      }
    ];
    qemu = {
      serialConsole = false;
      # Access the recovery console only through the MicroVM state directory on the host
      extraArgs = [
        "-chardev"
        "socket,id=console,path=console.sock,server=on,wait=off"
        "-serial"
        "chardev:console"
      ];
    };
  };
}
