{ config, lib }:
let
  startPage = "file://${config.xdg.configHome}/qutebrowser/startpage/index.html";
  inFirejail =
    (config.programs.firejail.enable or false)
    && (config.programs.firejail.wrappedBinaries.qutebrowser.enable or false);
  editorCmd =
    if inFirejail then
      config.oix.defaults.resolved.editor.sandboxLaunch
    else
      config.oix.defaults.resolved.editor.command;
in
{
  window = {
    hide_decoration = true;
    transparent = true;
  };
  qt = {
    force_platformtheme = "flatpak";
  };
  colors.webpage.darkmode = {
    enabled = true;
    policy.images = "never";
  };
  scrolling = {
    smooth = true;
  };

  tabs = {
    show = "always";
    favicons.scale = 1.0;
    indicator.width = 2;
    title = {
      alignment = "left";
      format = "{audio}{current_title}";
      format_pinned = "{audio}";
    };
  };
  statusbar = {
    widgets = [
      "keypress"
      "search_match"
      "url"
      "progress"
      "scroll"
    ];
  };
  completion = {
    shrink = true;
    height = "30%";
    web_history = {
      exclude = [ ];
      max_items = -1;
    };
  };
  hints.radius = 6;
  keyhint.radius = 10;
  prompt.radius = 12;

  url = {
    default_page = lib.mkDefault startPage;
    start_pages = lib.mkDefault [ startPage ];
  };
  content = {
    blocking = {
      enabled = true;
      method = "auto";
      hosts = {
        block_subdomains = true;
        lists = [
          "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"
        ];
      };
      whitelist = [ ];
    };
  };

  editor = lib.optionalAttrs (editorCmd != null) {
    command = editorCmd ++ [ "{file}" ];
  };
}
