{ config, lib, ... }:
{
  programs.nixvim.plugins.tmux-navigator = lib.mkIf config.programs.tmux.enable {
    enable = true;
    lazyLoad = {
      enable = true;
      settings = {
        cmd = [
          "TmuxNavigateLeft"
          "TmuxNavigateDown"
          "TmuxNavigateUp"
          "TmuxNavigateRight"
          "TmuxNavigatePrevious"
        ];
        event = "TermEnter";
        keys = [
          "<C-h>"
          "<C-j>"
          "<C-k>"
          "<C-l>"
          "<C-\\>"
        ];
      };
    };
  };
}
