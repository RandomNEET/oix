{
  programs.nixvim.plugins.blink-cmp = {
    enable = true;
    settings = {
      appearance = {
        nerd_font_variant = "normal";
        use_nvim_cmp_as_default = true;
      };
      completion = {
        accept = {
          auto_brackets = {
            enabled = true;
            semantic_token_resolution = {
              enabled = false;
            };
          };
        };
        documentation = {
          auto_show = true;
        };
      };
      keymap = {
        preset = "super-tab";
      };
      signature = {
        enabled = true;
      };
      sources = {
        default = [
          "lsp"
          "buffer"
          "snippets"
          "path"
        ];
      };
    };
    # Keep LSP capabilities available before completion starts
    luaConfig = {
      pre = ''
        vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter" }, {
          once = true,
          callback = function()
      '';
      post = ''
          end,
        })
      '';
    };
  };
}
