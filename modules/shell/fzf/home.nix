{
  osConfig,
  config,
  lib,
  ...
}:
let
  inherit (lib) optionalAttrs;
in
{
  config = lib.mkMerge [
    {
      programs.fzf = lib.mkMerge [
        {
          enable = true;
          enableBashIntegration = true;
          enableZshIntegration = true;
          defaultOptions = [
            "--height 40%"
            "--layout=reverse"
            "--border"
          ];
          historyWidget = {
            options = [
              "--sort"
              "--exact"
            ];
          };
        }
        (optionalAttrs config.programs.atuin.enable {
          historyWidget.command = "";
        })
        (optionalAttrs config.programs.television.enable {
          fileWidget.command = "";
        })
        (optionalAttrs config.programs.tmux.enable {
          tmux.enableShellIntegration = true;
        })
        (optionalAttrs config.programs.bat.enable {
          fileWidget.options = [ "--preview 'bat --color=always --style=numbers --line-range=:500 {}'" ];
        })
        (optionalAttrs config.programs.eza.enable {
          changeDirWidget.options = [ "--preview 'eza --tree --color=always {} | head -200'" ];
        })
        (optionalAttrs config.programs.fd.enable {
          defaultCommand = "fd --type f --strip-cwd-prefix";
          fileWidget.command = lib.mkDefault "fd --type f --strip-cwd-prefix";
          changeDirWidget.command = "fd --type d --strip-cwd-prefix";
        })
      ];
    }
    (optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
      programs.fzf.colors.bg = lib.mkForce "-1";
      stylix.targets.fzf.enable = true;
    })
  ];
}
