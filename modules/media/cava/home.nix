{
  osConfig,
  config,
  lib,
  ...
}:
{
  programs.cava = {
    enable = true;
    settings = {
      general = {
        framerate = 60;
        sensitivity = 100;
        autosens = 1;
      };
    }
    // lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
      color = with config.lib.stylix.colors.withHashtag; {
        gradient = 1;
        gradient_count = 7;
        gradient_color_1 = "'${base0E}'";
        gradient_color_2 = "'${base0D}'";
        gradient_color_3 = "'${base0C}'";
        gradient_color_4 = "'${base0B}'";
        gradient_color_5 = "'${base0A}'";
        gradient_color_6 = "'${base09}'";
        gradient_color_7 = "'${base08}'";
      };
    };
  };
}
