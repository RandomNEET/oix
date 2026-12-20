{
  programs.nixvim.plugins.mini-surround = {
    enable = true;
    settings = {
      mappings = {
        add = "gsa";
        delete = "gsd";
        find = "gsf";
        find_left = "gsF";
        highlight = "gsh";
        replace = "gsr";
      };
    };
    lazyLoad = {
      enable = true;
      settings = {
        keys = [
          {
            __unkeyed-1 = "gsa";
            mode = [
              "n"
              "x"
            ];
          }
          "gsd"
          "gsf"
          "gsF"
          "gsh"
          "gsr"
          {
            __unkeyed-1 = "gsn";
            __unkeyed-2 = "<cmd>lua MiniSurround.update_n_lines()<cr>";
            desc = "Update surround search range";
          }
        ];
      };
    };
  };
}
