{
  lib,
  pkgs,
  meta,
  ...
}:
{
  nix = {
    settings = {
      substituters = [
        "https://mirrors.ustc.edu.cn/nix-channels/store?priority=30"
        "https://cache.nixos.org?priority=40"
      ];
      extra-substituters = [ "https://nix-community.cachix.org" ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      allowed-users = [
        "root"
        "@wheel"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
    };
    optimise = {
      automatic = true;
      dates = "weekly";
      persistent = true;
      randomizedDelaySec = "60min";
    };
    registry = lib.mkIf (meta.flake != null) {
      oix = {
        to = {
          type = "path";
          path = meta.flake;
        };
      };
    };
    package = pkgs.lixPackageSets.stable.lix;
  };
}
