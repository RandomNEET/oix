{ pkgs, ... }:
{
  programs.thunar = {
    enable = true;
    plugins = import ./plugins.nix pkgs;
  };

  services.tumbler.enable = true;
}
