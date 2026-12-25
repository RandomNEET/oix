{
  config,
  lib,
  pkgs,
  mylib,
  ...
}:
let
  useTermFileChooser = mylib.home.anyUser (
    user: user.oix.defaults.resolved.fileManager.isTerminal
  ) config;
in
{
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ]
    ++ lib.optional useTermFileChooser pkgs.xdg-desktop-portal-termfilechooser;
    configPackages = [
      pkgs.xdg-desktop-portal-gtk
    ]
    ++ lib.optional useTermFileChooser pkgs.xdg-desktop-portal-termfilechooser;
  };

  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
  ];
}
