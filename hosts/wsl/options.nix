{
  inputs,
  lib,
  pkgs,
  meta,
  ...
}:
let
  username = "howl";
  inherit (lib) mkForce;
in
{
  imports = [ inputs.nixos-wsl.nixosModules.default ];

  oix = {
    appearance = {
      themes = {
        list = [ "catppuccin-mocha" ];
        polarity = "dark";
      };
    };
  };

  wsl = {
    enable = true;
    defaultUser = username;
  };

  users = {
    users = {
      "${username}" = {
        isNormalUser = true;
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
        ];
        shell = pkgs.zsh;
      };
    };
    mutableUsers = lib.mkForce true;
  };
  networking = {
    hostName = meta.hostname;
  };

  boot.loader.systemd-boot.enable = mkForce false;
  networking.wireless.enable = mkForce false;
  security.apparmor.enable = mkForce false;
}
