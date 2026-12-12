{
  osConfig,
  config,
  lib,
  ...
}:
{
  config = lib.mkMerge [
    {
      programs.foot = {
        enable = true;
        settings = {
          mouse = {
            hide-when-typing = "yes";
          };
          key-bindings = {
            clipboard-copy = "Control+Shift+c";
            clipboard-paste = "Control+Shift+v";
            scrollback-up-line = "Control+Shift+Up Control+Shift+k";
            scrollback-down-line = "Control+Shift+Down Control+Shift+j";
            scrollback-up-page = "Control+Shift+Page_Up";
            scrollback-down-page = "Control+Shift+Page_Down";
            scrollback-home = "Control+Shift+Home";
            scrollback-end = "Control+Shift+End";
            search-start = "Control+Shift+slash";
            font-increase = "Control+Shift+equal";
            font-decrease = "Control+Shift+minus";
            font-reset = "Control+Shift+0";
            show-urls-launch = "Control+Shift+u";
            unicode-input = "none";
          };
        };
        server.enable = true;
      };
      systemd.user.services.foot.Service.Environment = lib.mkIf (
        config.programs.foot.server.enable && config.programs.tmux.secureSocket
      ) "TMUX_TMPDIR=%t";

      oix.defaults.terminal = lib.mkDefault "foot";
    }
    (lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
      programs.foot = {
        settings = {
          colors-dark = {
            blur = "yes";
            alpha-mode = "matching";
          };
          colors-light = {
            blur = "yes";
            alpha-mode = "matching";
          };
        };
      };
      stylix = {
        opacity.terminal = 0.8;
        targets.foot.enable = true;
      };
    })
  ];
}
