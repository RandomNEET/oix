{
  programs.nixvim = {
    extraConfigLua = ''
      require("lz.n").load({ { "nvim.undotree", cmd = "Undotree" } })
    '';
    keymaps = [
      {
        mode = "n";
        key = "<leader>u";
        action = "<cmd>Undotree<cr>";
        options = {
          desc = "Open UndoTree";
        };
      }
    ];
  };
}
