{
  programs.nixvim.plugins.better-escape = {
    enable = true;
    settings = {
      default_mappings = false;
      mappings = {
        i = {
          j = {
            k = "<Esc>";
            j = "<Esc>";
          };
        };
        c = {
          j = {
            k = "<C-c>";
            j = "<C-c>";
          };
        };
        t = {
          j = {
            k = "<C-\\><C-n>";
          };
        };
        s = {
          j = {
            k = "<Esc>";
          };
        };
      };
      timeout = 300;
    };
    lazyLoad = {
      enable = true;
      settings = {
        event = [
          "InsertEnter"
          "CmdlineEnter"
          "TermEnter"
          "ModeChanged *:s"
        ];
      };
    };
  };
}
