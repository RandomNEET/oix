{
  osConfig,
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.w3m = lib.mkMerge [
    {
      enable = true;
      settings = {
        confirm_qq = 0;
        vi_prec_num = 1;
        smartcase_search = 1;
      };
    }
    (
      if (osConfig.oix.desktop.enable or false) then
        {
          w3mImg2Sixel = "img2sixel";
          extraPackages = with pkgs; [ libsixel ];
          settings = {
            display_image = 1;
            auto_image = 1;
          }
          // lib.optionalAttrs (!config.oix.defaults.resolved.browser.isTerminal) {
            extbrowser = config.oix.defaults.resolved.browser.exe;
          };
        }
      else
        {
          package = pkgs.w3m-nographics;
        }
    )
  ];

  oix.defaults.browser = lib.mkDefault "w3m";
}
