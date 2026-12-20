{ pkgs, ... }:
{
  programs.nixvim = {
    extraPlugins = [
      {
        plugin = pkgs.vimPlugins.vim-startuptime;
        optional = true;
      }
    ];
    plugins.lz-n.plugins = [
      {
        __unkeyed-1 = "vim-startuptime";
        cmd = "StartupTime";
      }
    ];
    globals = {
      startuptime_tries = 10;
      startuptime_exe_path = "nvim";
    };
  };
}
