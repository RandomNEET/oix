{
  osConfig,
  config,
  lib,
  pkgs,
  mylib,
  ...
}:
let
  themesEnabled = osConfig.oix.appearance.themes.enable or false;
  colors = config.lib.stylix.colors.withHashtag;
  primaryColor = mylib.theme.getThemePrimaryColor colors config.stylix.base16Scheme;
  secondaryGradientColor = if primaryColor == colors.base0C then colors.base0D else colors.base0C;

  # cd_on_quit wrapper
  spfShellWrapper = ''
    spf() {
      if SPF_LAST_DIR="$(command superfile path-list --lastdir-file)"; then
        export SPF_LAST_DIR
      else
        SPF_LAST_DIR=""
      fi

      command superfile "$@"

      [ ! -f "$SPF_LAST_DIR" ] || {
        . "$SPF_LAST_DIR"
        rm -f -- "$SPF_LAST_DIR" > /dev/null
      }
    }
  '';
in
{
  config = lib.mkMerge [
    {
      programs = {
        superfile = {
          enable = true;
          firstUseCheck = false;
          settings = {
            cd_on_quit = true;
            default_sort_type = 4; # natural sort
            auto_check_update = false;
            ignore_missing_fields = true;

            transparent_background = true;
            enable_file_preview_border = true;
            code_previewer = if config.programs.bat.enable then "bat" else "";

            metadata = true;
            zoxide_support = config.programs.zoxide.enable;
          };
        };

        bash.initExtra = lib.mkIf config.programs.bash.enable spfShellWrapper;
        zsh.initContent = lib.mkIf config.programs.zsh.enable spfShellWrapper;
      };

      home.packages = with pkgs; [
        # spf alias
        (runCommand "superfile-spf-bin" { } ''
          mkdir -p "$out/bin"
          ln -s ${lib.getExe config.programs.superfile.package} "$out/bin/spf"
        '')
        ffmpeg # video thumbnail preview
        poppler-utils # pdf thumbnail preview
        ghostscript_headless # ps and eps thumbnail preview
      ];

      oix.defaults.fileManager = lib.mkDefault "superfile";
    }

    (lib.optionalAttrs themesEnabled {
      programs.superfile = {
        settings.theme = "stylix";
        themes.stylix = {
          full_screen_fg = colors.base05;
          full_screen_bg = colors.base00;

          gradient_color = [
            primaryColor
            secondaryGradientColor
          ];

          file_panel_fg = colors.base05;
          file_panel_bg = colors.base00;
          file_panel_border = colors.base03;
          file_panel_border_active = primaryColor;
          file_panel_top_directory_icon = colors.base0B;
          file_panel_top_path = primaryColor;
          file_panel_item_selected_fg = colors.base0C;
          file_panel_item_selected_bg = colors.base01;

          footer_fg = colors.base05;
          footer_bg = colors.base00;
          footer_border = colors.base03;
          footer_border_active = colors.base0B;

          sidebar_fg = colors.base05;
          sidebar_bg = colors.base00;
          sidebar_title = colors.base0C;
          sidebar_border = colors.base00;
          sidebar_border_active = colors.base08;
          sidebar_item_selected_fg = primaryColor;
          sidebar_item_selected_bg = colors.base01;
          sidebar_divider = colors.base03;

          modal_fg = colors.base05;
          modal_bg = colors.base00;
          modal_border_active = primaryColor;
          modal_cancel_fg = colors.base00;
          modal_cancel_bg = colors.base08;
          modal_confirm_fg = colors.base00;
          modal_confirm_bg = colors.base0C;

          help_menu_hotkey = colors.base0C;
          help_menu_title = primaryColor;

          cursor = colors.base06;
          correct = colors.base0B;
          error = colors.base08;
          hint = colors.base0C;
          cancel = colors.base08;
        };
      };
    })
  ];
}
