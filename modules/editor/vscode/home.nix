{
  osConfig,
  lib,
  pkgs,
  ...
}:
{
  programs.vscode = {
    enable = true;
    package = pkgs.vscode-fhs;
    mutableExtensionsDir = true;

    profiles.default = {
      mutableUserSettings = true;
      enableUpdateCheck = false;

      userSettings = {
        # Languages
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = lib.getExe pkgs.nil;
        "nix.serverSettings".nil.formatting.command = [ (lib.getExe pkgs.nixfmt) ];

        # Vim
        "vscode-neovim.neovimClean" = true;
        "vscode-neovim.afterInitConfig" = [
          "set clipboard=unnamedplus"
          "set ignorecase smartcase"
        ];
        "extensions.experimental.affinity" = {
          "asvetliakov.vscode-neovim" = 1;
        };

        # Editor
        "editor.cursorSurroundingLines" = 8;
        "editor.guides.indentation" = true;
        "editor.guides.highlightActiveIndentation" = true;
        "editor.parameterHints.enabled" = true;
        "editor.semanticHighlighting.enabled" = true;
        "editor.suggest.showIcons" = true;
        "editor.lineNumbers" = "relative";
        "editor.formatOnSave" = true;
        "editor.smoothScrolling" = true;

        # Files
        "files.trimTrailingWhitespace" = true;
        "files.insertFinalNewline" = true;

        # Search
        "search.smartCase" = true;

        # UI
        "workbench.editor.showIcons" = true;
        "workbench.editor.decorations.colors" = true;
        "workbench.startupEditor" = "none";

        # Misc
        "telemetry.telemetryLevel" = "off";
        "extensions.ignoreRecommendations" = true;
      };

      extensions = with pkgs.vscode-extensions; [
        asvetliakov.vscode-neovim
        ms-vscode-remote.remote-ssh
        ms-vscode-remote.remote-ssh-edit
        ms-vscode.remote-explorer
        esbenp.prettier-vscode
        jnoortheen.nix-ide
      ];
    };
  };

  oix.defaults.editor = lib.mkDefault "vscode";
}
// lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
  stylix.targets.vscode.enable = true;
}
