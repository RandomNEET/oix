{ mylib, meta, ... }:
{
  imports = [
    (mylib.module.mkModule ./. meta)
    ../shared/base
    ../shared/security
    ../shared/xdg
    ../shared/noctalia
    ../shared/fcitx5
    ../shared/storage
    ../shared/packages
    ../shared/flatpak
    ../shared/wallpaper
  ];
}
