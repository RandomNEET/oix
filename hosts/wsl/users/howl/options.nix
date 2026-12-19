{ config, ... }:
{
  oix = {
    defaults = {
      editor = "nvim";
      fileManager = "yazi";
    };
  };

  programs = {
    ssh = {
      includes = [ "config.d/*.conf" ];
    };
  };

  xdg = {
    userDirs = {
      enable = true;
      desktop = "${config.home.homeDirectory}/dsk";
      documents = "${config.home.homeDirectory}/doc";
      download = "${config.home.homeDirectory}/dls";
      music = "${config.home.homeDirectory}/mus";
      pictures = "${config.home.homeDirectory}/pic";
      videos = "${config.home.homeDirectory}/vid";
      templates = "${config.home.homeDirectory}/tpl";
      publicShare = "${config.home.homeDirectory}/pub";
    };
  };
}
