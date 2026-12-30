{
  config,
  lib,
  pkgs,
  meta,
  ...
}:
let
  username = "howl";
in
{
  oix = {
    hardware = {
      gpu = "nvidia";
      display = {
        info = [
          {
            output = "DP-1";
            width = 3840;
            height = 2160;
            orientation = "landscape";
          }
          {
            output = "HDMI-A-1";
            width = 2160;
            height = 3840;
            orientation = "portrait";
          }
        ];
        ddcutil = {
          users = [ username ];
        };
      };
      power = {
        hibernate = false;
      };
    };
    storage = {
      impermanence = {
        persistDir = "/nix/persist";
      };
    };
    appearance = {
      themes = {
        list = [
          "catppuccin-mocha"
          "gruvbox-dark-hard"
          "kanagawa"
          "nord"
          "tokyo-night-dark"
        ];
        polarity = "dark";
      };
    };
  };

  services = {
    dae = {
      configFile = "/run/secrets/dae";
    };
    openssh = {
      authorizedKeysFiles = [ "/run/secrets/ssh/%u@${meta.hostname}" ];
    };
    btrfs = {
      autoScrub = {
        enable = true;
        interval = "monthly";
      };
    };
    snapper = {
      configs = {
        home = {
          SUBVOLUME = "/home";
          ALLOW_USERS = [ username ];
          TIMELINE_CREATE = true;
          TIMELINE_CLEANUP = true;
          TIMELINE_LIMIT_HOURLY = 12;
          TIMELINE_LIMIT_DAILY = 0;
          TIMELINE_LIMIT_MONTHLY = 0;
          TIMELINE_LIMIT_YEARLY = 0;
        };
      };
    };
    udev = {
      extraRules = ''
        # Allow the active local user to access Keychron Q1 Ultra 8K via WebHID (Keychron Launcher)
        SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="1210", MODE="0660", GROUP="users"
        # Disable wake-on-USB for Logitech G502X Receiver to prevent accidental wakeups from sleep/suspend
        ACTION=="add", SUBSYSTEM=="usb", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c547", ENV{DEVTYPE}=="usb_device", ATTR{power/wakeup}="disabled"
      '';
    };
  };
  systemd = {
    services = {
      dae.after = [ "sops-nix.service" ];
    };
  };
  virtualisation = {
    libvirtd = {
      hooks = {
        qemu = {
          auto-mount = pkgs.writeShellScript "auto-mount" ''
            # Set PATH for the script environment
            export PATH="${
              lib.makeBinPath [
                pkgs.util-linux
                pkgs.coreutils
              ]
            }:$PATH"

            # Logic for VM: win11-native
            VM_NAME="win11-native"
            if [ "$1" = "$VM_NAME" ]; then
                case "$2" in
                    prepare)
                        # Unmount before VM starts
                        umount -l /mnt/ssd || true 
                        ;;
                    stopped|release)
                        # Re-mount after VM stops
                        if ! mountpoint -q /mnt/ssd; then
                            mount /mnt/ssd || true
                        fi
                        ;;
                esac
            fi
          '';
        };
      };
    };
  };
  environment = {
    systemPackages = with pkgs; [ veracrypt ];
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
          "podman"
        ];
        shell = pkgs.zsh;
      };
    };
  };
  networking = {
    firewall = {
      allowedTCPPorts = [
        53317 # localsend
      ];
    };
    hostName = meta.hostname;
  };
  nix = {
    settings = {
      allowed-users = [ username ];
    };
    extraOptions = ''
      !include ${config.sops.secrets."nix/access-tokens".path}
    '';
  };
  boot = {
    kernelPackages = pkgs.linuxPackages_zen;
  };

  sops = {
    secrets = {
      "nix/access-tokens" = {
        sopsFile = ./secrets.yaml;
        mode = "0440";
        group = "wheel";
      };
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
      dae.sopsFile = ./secrets.yaml;
    };
  };
}
