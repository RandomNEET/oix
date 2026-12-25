{
  osConfig,
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.zed-editor = {
    enable = true;
    defaultEditor = config.oix.defaults.editor == "zed";

    mutableUserSettings = true;
    mutableUserKeymaps = true;
    mutableUserTasks = true;
    mutableUserDebug = true;

    userSettings = {
      # Languages
      languages = {
        Nix = {
          language_servers = [ "nil" ];
          formatter.external.command = lib.getExe pkgs.nixfmt;
        };
      };
      lsp = {
        nil = {
          binary.path = lib.getExe pkgs.nil;
        };
      };

      # Vim
      vim_mode = true;
      vim = {
        toggle_relative_line_numbers = true;
        use_smartcase_find = true;
      };

      # Editor
      auto_signature_help = true;
      completion_menu_item_kind = "symbol";
      format_on_save = "on";
      indent_guides.coloring = "indent_aware";
      semantic_tokens = "combined";
      vertical_scroll_margin = 8;
      which_key.enabled = true;

      # Files
      remove_trailing_whitespace_on_save = true;
      ensure_final_newline_on_save = true;

      # Search
      use_smartcase_search = true;

      # UI
      tabs = {
        file_icons = true;
        git_status = true;
      };
      title_bar.show_branch_status_icon = true;

      # Misc
      auto_update = false;
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
      edit_predictions.allow_data_collection = "no";
    };

    extensions = [ "nix" ];
  };

  oix.defaults.editor = lib.mkDefault "zed";
}
// lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
  stylix.targets.zed.enable = true;
}
