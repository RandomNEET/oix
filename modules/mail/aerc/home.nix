# Accounts opt in separately with accounts.email.accounts.<name>.aerc.enable.
{
  osConfig,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    escapeShellArgs
    getExe
    getExe'
    optionalAttrs
    ;
  desktopEnabled = osConfig.oix.desktop.enable or false;
  themesEnabled = osConfig.oix.appearance.themes.enable or false;
  colors = config.lib.stylix.colors.withHashtag;
  inFirejail =
    (config.programs.firejail.enable or false)
    && (config.programs.firejail.wrappedBinaries.aerc.enable or false);
  editorCmd =
    if inFirejail then
      config.oix.defaults.resolved.editor.sandboxLaunch
    else
      config.oix.defaults.resolved.editor.command;
  browserCmd =
    if inFirejail then
      config.oix.defaults.resolved.browser.sandboxLaunch
    else
      config.oix.defaults.resolved.browser.command;
in
{
  programs.aerc = {
    enable = true;
    includeDefaultBinds = true;
    extraBinds = {
      messages = {
        q = ":quit<Enter>";
        R = ":check-mail<Enter>";
      };
    };
    extraConfig = {
      general = {
        unsafe-accounts-conf = "true";
        pgp-provider = "auto";
      };
      ui = {
        mouse-enabled = "true";
        border-char-vertical = "│";
        border-char-horizontal = "─";
      }
      // optionalAttrs themesEnabled {
        styleset-name = "stylix";
      };
      filters = {
        "text/plain" = "wrap -w 100 | colorize";
        "text/html" = "! ${getExe pkgs.w3m} -I UTF-8 -T text/html";
        "text/calendar" = "calendar";
        "text/\\*" = "${getExe pkgs.bat} -fP --file-name=\"$AERC_FILENAME\" --style=plain";
        ".headers" = "colorize";
        "message/delivery-status" = "colorize";
        "message/rfc822" = "${getExe pkgs.caeml} | colorize";
        "application/mbox" = "${getExe pkgs.catbox} -c caeml | colorize";
        "application/pdf" = "${getExe' pkgs.poppler-utils "pdftotext"} - -l 10 -nopgbrk -q - | fmt -w 100";
        ".filename,~.*\\.csv" = "column -t --separator=\",\"";
      };
      openers =
        optionalAttrs (browserCmd != null) {
          "x-scheme-handler/http*" = "${escapeShellArgs browserCmd} {}";
          "text/html" = "${escapeShellArgs browserCmd} {}";
        }
        // optionalAttrs (editorCmd != null) {
          "text/plain" = "${escapeShellArgs editorCmd} {}";
        }
        // optionalAttrs desktopEnabled { use-terminal-pinentry = "true"; }
        // optionalAttrs config.programs.swayimg.enable { "image/*" = "${getExe pkgs.swayimg} {}"; }
        // optionalAttrs config.programs.zathura.enable { "application/pdf" = "${getExe pkgs.zathura} {}"; }
        // optionalAttrs config.programs.thunderbird.enable {
          "message/rfc822" = "${getExe pkgs.thunderbird}";
        };
    };
    stylesets = lib.mkIf themesEnabled {
      stylix = ''
        # Default styles
        *.default=true
        *.normal=true
        default.fg=${colors.base05}

        # Message types
        error.fg=${colors.base08}
        warning.fg=${colors.base09}
        success.fg=${colors.base0B}

        # Tabs
        tab.fg=${colors.base03}
        tab.bg=${colors.base01}
        tab.selected.fg=${colors.base05}
        tab.selected.bg=${colors.base00}
        tab.selected.bold=true

        # Border
        border.fg=${colors.base01}
        border.bold=true

        # Message list
        msglist_unread.bold=true
        msglist_flagged.fg=${colors.base0A}
        msglist_flagged.bold=true
        msglist_result.fg=${colors.base0D}
        msglist_result.bold=true
        msglist_*.selected.bold=true
        msglist_*.selected.bg=${colors.base02}

        # Directory list
        dirlist_*.selected.bold=true
        dirlist_*.selected.bg=${colors.base02}

        # Status line
        statusline_default.fg=${colors.base04}
        statusline_default.bg=${colors.base02}
        statusline_error.bold=true
        statusline_success.bold=true

        # Selector and completion
        selector_focused.bg=${colors.base02}
        completion_default.selected.bg=${colors.base02}

        # Viewer section
        [viewer]
        url.fg=${colors.base0D}
        url.underline=true
        header.bold=true
        signature.dim=true

        # Diff highlighting
        diff_meta.bold=true
        diff_chunk.fg=${colors.base0D}
        diff_chunk_func.fg=${colors.base0D}
        diff_chunk_func.bold=true
        diff_add.fg=${colors.base0B}
        diff_del.fg=${colors.base08}

        # Quote levels
        quote_*.fg=${colors.base03}
        quote_1.fg=${colors.base04}
      '';
    };
  };
}
