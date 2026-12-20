{
  programs.nixvim.plugins.flash = {
    enable = true;
    lazyLoad = {
      enable = true;
      settings = {
        keys =
          map
            (key: {
              __unkeyed-1 = key;
              mode = [
                "n"
                "x"
                "o"
              ];
            })
            [
              "f"
              "F"
              "t"
              "T"
            ]
          ++ [
            {
              __unkeyed-1 = "s";
              __unkeyed-2 = "<cmd>lua require('flash').jump()<cr>";
              mode = [
                "n"
                "x"
                "o"
              ];
              desc = "Flash";
            }
            {
              __unkeyed-1 = "S";
              __unkeyed-2 = "<cmd>lua require('flash').treesitter()<cr>";
              mode = [
                "n"
                "x"
                "o"
              ];
              desc = "Flash Treesitter";
            }
            {
              __unkeyed-1 = "r";
              __unkeyed-2 = "<cmd>lua require('flash').remote()<cr>";
              mode = "o";
              desc = "Remote Flash";
            }
            {
              __unkeyed-1 = "R";
              __unkeyed-2 = "<cmd>lua require('flash').treesitter_search()<cr>";
              mode = [
                "o"
                "x"
              ];
              desc = "Treesitter Search";
            }
            {
              __unkeyed-1 = "<c-s>";
              __unkeyed-2 = "<cmd>lua require('flash').toggle()<cr>";
              mode = "c";
              desc = "Toggle Flash Search";
            }
            {
              __unkeyed-1 = "<c-space>";
              __unkeyed-2.__raw = ''
                function()
                  require("flash").treesitter({
                    actions = {
                      ["<c-space>"] = "next",
                      ["<BS>"] = "prev"
                    }
                  })
                end
              '';
              mode = [
                "n"
                "x"
                "o"
              ];
              desc = "Treesitter Incremental Selection";
            }
          ];
      };
    };
  };
}
