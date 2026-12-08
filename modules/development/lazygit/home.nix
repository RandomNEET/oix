{
  osConfig,
  config,
  lib,
  ...
}:
{
  programs.lazygit = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    settings = {
      gui = {
        nerdFontsVersion = "3";
      };
      git = {
        paging = [
          {
            colorArg = "always";
            pager = "delta --dark --paging=never";
          }
        ];
        parseEmoji = true;
      };
      os = {
        disableStartupPopups = true;
      }
      // lib.optionalAttrs (config.oix.defaults.editor != null) {
        editPreset = config.oix.defaults.editor;
      };
    };
  };
}
// lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
  stylix.targets.lazygit.enable = true;
}
