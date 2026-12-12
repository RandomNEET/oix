{ osConfig, lib, ... }:
{
  config = lib.mkMerge [
    {
      programs.ghostty = {
        enable = true;
        enableBashIntegration = true;
        enableZshIntegration = true;
        clearDefaultKeybinds = true;
        settings = {
          confirm-close-surface = false;
          mouse-hide-while-typing = true;
          keybind = [
            "ctrl+shift+c=copy_to_clipboard"
            "ctrl+shift+v=paste_from_clipboard"
            "ctrl+shift+up=scroll_page_lines:-1"
            "ctrl+shift+k=scroll_page_lines:-1"
            "ctrl+shift+down=scroll_page_lines:1"
            "ctrl+shift+j=scroll_page_lines:1"
            "ctrl+shift+page_up=scroll_page_up"
            "ctrl+shift+page_down=scroll_page_down"
            "ctrl+shift+home=scroll_to_top"
            "ctrl+shift+end=scroll_to_bottom"
            "ctrl+shift+slash=start_search"
            "ctrl+shift+s=write_scrollback_file:open"
            "ctrl+shift+equal=increase_font_size:2"
            "ctrl+shift+minus=decrease_font_size:2"
            "ctrl+shift+0=reset_font_size"
          ];
          custom-shader = [
            "shaders/cursor_warp.glsl"
            "shaders/space.glsl"
          ];
          custom-shader-animation = "always";
        };
      };
      xdg.configFile = {
        "ghostty/shaders/cursor_warp.glsl".source = ./shaders/cursor_warp.glsl;
        "ghostty/shaders/space.glsl".source = ./shaders/space.glsl;
      };

      oix.defaults.terminal = lib.mkDefault "ghostty";
    }
    (lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
      programs.ghostty.settings.background-blur = true;
      stylix = {
        opacity.terminal = 0.8;
        targets.ghostty.enable = true;
      };
    })
  ];
}
