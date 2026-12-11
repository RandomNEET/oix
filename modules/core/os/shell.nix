{
  config,
  lib,
  mylib,
  ...
}:
let
  inherit (lib) mkMerge mkIf;
  hasHmBash = mylib.home.hasProgram "bash" config;
  hasHmZsh = mylib.home.hasProgram "zsh" config;
in
{
  programs = {
    bash = mkMerge [
      {
        enable = true;
      }
      (mkIf hasHmBash {
        completion.enable = false;
        promptInit = "";
      })
      (mkIf (!hasHmBash) {
        completion.enable = true;
      })
    ];
    zsh = mkMerge [
      {
        enable = true;
        enableCompletion = true;
      }
      (mkIf hasHmZsh {
        enableGlobalCompInit = false;
        promptInit = "";
      })
      (mkIf (!hasHmZsh) {
        enableGlobalCompInit = true;
        autosuggestions.enable = true;
        syntaxHighlighting.enable = true;
      })
    ];

  };

  environment.pathsToLink = mkIf hasHmBash [ "/share/bash-completion" ];
}
