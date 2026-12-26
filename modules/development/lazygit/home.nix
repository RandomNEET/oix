{
  osConfig,
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.lazygit = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    settings = {
      git = {
        diffRenderers = [
          {
            command = "${lib.getExe pkgs.delta} --{{colorScheme}} --paging=never --width={{width}} --line-numbers --navigate --side-by-side=180 --wrap-max-lines=unlimited";
          }
        ];
        parseEmoji = true;
      };
      os = lib.optionalAttrs (config.oix.defaults.editor != null) {
        editPreset = config.oix.defaults.editor;
      };
      gui = {
        expandFocusedSidePanel = true;
        nerdFontsVersion = "3";
        showRandomTip = false;
      };
      disableStartupPopups = true;
      update.days = 0;
    };
  };
}
// lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
  stylix.targets.lazygit.enable = true;
}
