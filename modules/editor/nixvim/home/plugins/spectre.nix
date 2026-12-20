{
  programs.nixvim.plugins.spectre = {
    enable = true;
    settings = {
      default = {
        find = {
          cmd = "rg";
          options = [
            "word"
            "hidden"
          ];
        };
        replace = {
          cmd = "sed";
        };
      };
      find_engine = {
        rg = {
          args = [
            "--color=never"
            "--no-heading"
            "--with-filename"
            "--line-number"
            "--column"
          ];
          cmd = "rg";
          options = {
            hidden = {
              desc = "hidden file";
              icon = "[H]";
              value = "--hidden";
            };
            ignore-case = {
              desc = "ignore case";
              icon = "[I]";
              value = "--ignore-case";
            };
            line = {
              desc = "match in line";
              icon = "[L]";
              value = "-x";
            };
            word = {
              desc = "match in word";
              icon = "[W]";
              value = "-w";
            };
          };
        };
      };
      is_insert_mode = false;
      live_update = true;
    };
    lazyLoad = {
      enable = true;
      settings = {
        cmd = "Spectre";
        keys = [
          {
            __unkeyed-1 = "<leader>S";
            __unkeyed-2 = "<cmd>lua require('spectre').toggle()<cr>";
            desc = "Toggle Spectre";
          }
          {
            __unkeyed-1 = "<leader>sW";
            __unkeyed-2 = "<cmd>lua require('spectre').open_visual({ select_word = true })<cr>";
            desc = "Search current word in Spectre";
          }
          {
            __unkeyed-1 = "<leader>sW";
            __unkeyed-2 = "<esc><cmd>lua require('spectre').open_visual()<cr>";
            mode = "x";
            desc = "Search selection in Spectre";
          }
          {
            __unkeyed-1 = "<leader>sp";
            __unkeyed-2 = "<cmd>lua require('spectre').open_file_search({ select_word = true })<cr>";
            desc = "Search current file in Spectre";
          }
        ];
      };
    };
  };
}
