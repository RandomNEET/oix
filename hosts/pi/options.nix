{
  inputs,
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
  imports = [
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.base
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.display-vc4
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.bluetooth
  ];

  oix = {
    hardware = {
      gpu = "none";
    };
    appearance = {
      themes = {
        list = [ "catppuccin-mocha" ];
        polarity = "dark";
      };
    };
  };

  services = {
    dae = {
      configFile = "/run/secrets/dae";
    };
    tailscale = {
      authKeyFile = "/run/secrets/tailscale";
    };
    openssh = {
      authorizedKeysFiles = [ "/run/secrets/ssh/${username}@${meta.hostname}" ];
      settings = {
        PasswordAuthentication = lib.mkForce true;
      };
    };
  };
  systemd = {
    defaultUnit = lib.mkForce "multi-user.target";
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
      tailscale.sopsFile = ./secrets.yaml;
    };
  };

  boot.tmp.useTmpfs = true;
}
