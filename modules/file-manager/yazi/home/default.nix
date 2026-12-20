{
  osConfig,
  config,
  lib,
  pkgs,
  mylib,
  meta,
  ...
}:
let
  inherit (lib) mkDefault mkIf mkMerge;
in
{
  programs.yazi = mkMerge [
    {
      enable = true;
      package = pkgs.yazi.override {
        _7zz = pkgs._7zz-rar;
      };
      enableBashIntegration = true;
      enableZshIntegration = true;
      shellWrapperName = "y";
      settings = import ./settings.nix { inherit osConfig mylib; };
      keymap = import ./keymap.nix { inherit lib meta; };
      theme = import ./theme.nix {
        inherit
          osConfig
          config
          lib
          mylib
          ;
      };
      initLua = builtins.readFile ./init.lua; # init.lua for yazi itself
    }
    (import ./plugins.nix {
      inherit
        osConfig
        config
        lib
        pkgs
        ;
    })
    (mkIf config.programs.zoxide.enable {
      initLua = ''
        require("zoxide"):setup({
          update_db = true,
        })
      '';
    })
  ];

  oix.defaults.fileManager = mkDefault "yazi";
}
