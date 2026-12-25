{
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  thunar = pkgs.thunar.override {
    thunarPlugins = import ./plugins.nix pkgs;
  };
in
{
  home.packages = lib.optionals (!osConfig.programs.thunar.enable) [
    thunar
    pkgs.gvfs
    pkgs.tumbler
    pkgs.xfconf
  ];

  oix.defaults.fileManager = lib.mkDefault "thunar";
}
