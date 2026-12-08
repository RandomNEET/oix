{
  osConfig,
  config,
  lib,
  pkgs,
  mylib,
  meta,
  ...
}:
{
  programs.yazi = lib.mkMerge [
    {
      enable = true;
      package = pkgs.yazi.override {
        _7zz = pkgs._7zz-rar;
      };
      enableBashIntegration = true;
      enableZshIntegration = true;
      shellWrapperName = "y";
      settings = import ./settings.nix { inherit osConfig mylib; };
      keymap = import ./keymap.nix { inherit meta; };
      theme = import ./theme.nix;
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
    (lib.mkIf config.programs.zoxide.enable {
      initLua = ''
        require("zoxide"):setup({
          update_db = true,
        })
      '';
    })
  ];

  oix.defaults.fileManager = lib.mkDefault "yazi";
}
// lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
  stylix.targets.yazi.enable = true;
}
