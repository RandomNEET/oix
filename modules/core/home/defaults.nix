{
  osConfig,
  config,
  lib,
  mylib,
  ...
}:
let
  inherit (lib) getExe getExe' optionalAttrs;
  cfg = config.oix.defaults;

  terminal =
    let
      isGhostty = cfg.terminal == "ghostty";
      isFoot = cfg.terminal == "foot";
    in
    {
      exe =
        if cfg.terminal == null then
          null
        else if (isFoot && config.programs.foot.server.enable) then
          "footclient"
        else
          cfg.terminal;
      bin =
        if isFoot then
          getExe' config.programs.foot.package "foot"
        else if cfg.terminal != null then
          getExe config.programs.${cfg.terminal}.package
        else
          null;
      classArg =
        appId:
        if isGhostty then "--class=${appId}" else "${if isFoot then "--app-id" else "--class"} ${appId}";
      desktop =
        if cfg.terminal == null then
          null
        else if isGhostty then
          "com.mitchellh.ghostty.desktop"
        else
          "${cfg.terminal}.desktop";
    };

  mkLaunch =
    {
      exe,
      isTerminal,
      appId,
    }:
    if exe == null then
      null
    else if isTerminal then
      (if terminal.exe != null then "${terminal.exe} ${terminal.classArg appId} -e ${exe}" else null)
    else
      exe;

  mkCommand =
    {
      term,
      cmd,
      isTerminal,
      args ? [ ],
    }:
    if cmd == null then
      null
    else if isTerminal then
      (
        if term != null then
          [
            term
            "-e"
            cmd
          ]
          ++ args
        else
          null
      )
    else
      [ cmd ] ++ args;

  editor =
    let
      isTerminal =
        !(builtins.elem cfg.editor [
          "zed"
          "vscode"
        ]);
      exe =
        if cfg.editor == "nvim" then
          "nvim"
        else if cfg.editor == "helix" then
          "hx"
        else if cfg.editor == "zed" then
          "zeditor"
        else if cfg.editor == "vscode" then
          "code"
        else
          null;
      bin =
        if (cfg.editor == "nvim" && (config.programs.nixvim.enable or false)) then
          getExe config.programs.nixvim.build.package
        else if cfg.editor == "helix" then
          getExe config.programs.helix.package
        else if cfg.editor == "zed" then
          getExe config.programs.zed-editor.package
        else if cfg.editor == "vscode" then
          getExe' config.programs.vscode.package "code"
        else
          null;
      args = if isTerminal then [ ] else [ "--wait" ];
      sandboxArgs =
        args
        ++ (
          if cfg.editor == "nvim" then
            [
              "--clean"
              "--cmd"
              "set clipboard=unnamedplus"
              "--cmd"
              "nnoremap q ZQ"
            ]
          else
            [ ]
        );
      launch = mkLaunch {
        inherit exe isTerminal;
        appId = "terminal.editor";
      };
      command = mkCommand {
        term = terminal.exe;
        cmd = exe;
        inherit isTerminal args;
      };
      sandboxLaunch = mkCommand {
        term = terminal.bin;
        cmd = bin;
        inherit isTerminal;
        args = sandboxArgs;
      };
    in
    {
      inherit
        exe
        isTerminal
        launch
        command
        sandboxLaunch
        ;
    };

  fileManager =
    let
      isTerminal = builtins.elem cfg.fileManager [
        "yazi"
        "superfile"
      ];
      exe =
        if cfg.fileManager == "yazi" then
          "yazi"
        else if cfg.fileManager == "superfile" then
          "superfile"
        else if cfg.fileManager == "thunar" then
          "thunar"
        else
          null;
      launch = mkLaunch {
        inherit exe isTerminal;
        appId = "terminal.fileManager";
      };
    in
    {
      inherit
        exe
        isTerminal
        launch
        ;
    };

  browser =
    let
      isTerminal = builtins.elem cfg.browser [ "w3m" ];
      exe = cfg.browser;
      bin =
        if (cfg.browser == "qutebrowser" && config.programs.qutebrowser.enable) then
          getExe' config.programs.qutebrowser.package "qutebrowser"
        else if (cfg.browser == "firefox" && config.programs.firefox.enable) then
          getExe' config.programs.firefox.finalPackage "firefox"
        else if (cfg.browser == "chromium" && config.programs.chromium.enable) then
          getExe' config.programs.chromium.finalPackage "chromium"
        else if (cfg.browser == "w3m" && config.programs.w3m.enable) then
          getExe' config.programs.w3m.finalPackage "w3m"
        else
          null;
      launch = mkLaunch {
        inherit exe isTerminal;
        appId = "terminal.browser";
      };
      command = mkCommand {
        term = terminal.exe;
        cmd = exe;
        inherit isTerminal;
      };
      sandboxLaunch = mkCommand {
        term = terminal.bin;
        cmd = bin;
        inherit isTerminal;
      };
    in
    {
      inherit
        exe
        isTerminal
        launch
        command
        sandboxLaunch
        ;
    };
in
{
  oix.defaults.resolved = {
    inherit
      terminal
      editor
      fileManager
      browser
      ;
  };

  home.sessionVariables =
    optionalAttrs (cfg.terminal != null) {
      TERMINAL = cfg.terminal;
    }
    // optionalAttrs (cfg.browser != null) {
      BROWSER = cfg.browser;
    }
    // optionalAttrs (cfg.editor == "vscode") {
      EDITOR = "code --wait";
      VISUAL = "code --wait";
    };

  assertions = [
    {
      assertion = cfg.editor != "nvim" || (config.programs.nixvim.enable or false);
      message = "oix.defaults.editor is set to 'nvim', but modules/editor/nixvim is not imported.";
    }
    {
      assertion = cfg.editor != "helix" || config.programs.helix.enable;
      message = "oix.defaults.editor is set to 'helix', but modules/editor/helix is not imported.";
    }
    {
      assertion = cfg.editor != "zed" || config.programs.zed-editor.enable;
      message = "oix.defaults.editor is set to 'zed', but modules/editor/zed is not imported.";
    }
    {
      assertion = cfg.editor != "vscode" || config.programs.vscode.enable;
      message = "oix.defaults.editor is set to 'vscode', but modules/editor/vscode is not imported.";
    }
    {
      assertion = cfg.fileManager != "yazi" || config.programs.yazi.enable;
      message = "oix.defaults.fileManager is set to 'yazi', but modules/file-manager/yazi is not imported.";
    }
    {
      assertion = cfg.fileManager != "superfile" || config.programs.superfile.enable;
      message = "oix.defaults.fileManager is set to 'superfile', but modules/file-manager/superfile is not imported.";
    }
    {
      assertion =
        cfg.fileManager != "thunar"
        || osConfig.programs.thunar.enable
        || mylib.pkgs.hasHomePackage "thunar" config;
      message = "oix.defaults.fileManager is set to 'thunar', but modules/file-manager/thunar is not imported.";
    }
    {
      assertion = cfg.terminal != "ghostty" || config.programs.ghostty.enable;
      message = "oix.defaults.terminal is set to 'ghostty', but modules/terminal/ghostty is not imported.";
    }
    {
      assertion = cfg.terminal != "kitty" || config.programs.kitty.enable;
      message = "oix.defaults.terminal is set to 'kitty', but modules/terminal/kitty is not imported.";
    }
    {
      assertion = cfg.terminal != "foot" || config.programs.foot.enable;
      message = "oix.defaults.terminal is set to 'foot', but modules/terminal/foot is not imported.";
    }
    {
      assertion = cfg.browser != "qutebrowser" || config.programs.qutebrowser.enable;
      message = "oix.defaults.browser is set to 'qutebrowser', but modules/browser/qutebrowser is not imported.";
    }
    {
      assertion = cfg.browser != "firefox" || config.programs.firefox.enable;
      message = "oix.defaults.browser is set to 'firefox', but modules/browser/firefox is not imported.";
    }
    {
      assertion = cfg.browser != "chromium" || config.programs.chromium.enable;
      message = "oix.defaults.browser is set to 'chromium', but modules/browser/chromium is not imported.";
    }
    {
      assertion = cfg.browser != "w3m" || config.programs.w3m.enable;
      message = "oix.defaults.browser is set to 'w3m', but modules/browser/w3m is not imported.";
    }
  ];
}
