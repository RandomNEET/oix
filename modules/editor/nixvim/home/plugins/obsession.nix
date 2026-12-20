{ pkgs, ... }:
{
  programs.nixvim = {
    extraPlugins = [
      {
        plugin = pkgs.vimPlugins.vim-obsession;
        optional = true;
      }
    ];
    plugins.lz-n.plugins = [
      {
        __unkeyed-1 = "vim-obsession";
        cmd = "Obsession";
        event = "SessionLoadPost";
      }
    ];
    keymaps = [
      {
        mode = "n";
        key = "<leader>sr";
        action = "<cmd>Obsession<cr>";
        options = {
          desc = "Toggle session recording";
          silent = true;
        };
      }
      {
        mode = "n";
        key = "<leader>sl";
        action = ":source Session.vim<cr>";
        options = {
          desc = "Load local session";
          silent = true;
        };
      }
    ];
  };
}
