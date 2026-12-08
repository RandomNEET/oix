{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) optional optionalAttrs;
  terminal = import ../scripts/terminal.nix { inherit config; };
  useTermFileChooser = builtins.elem config.oix.defaults.fileManager [
    "yazi"
    "superfile"
  ];
in
{
  xdg = {
    enable = true;
    portal = {
      enable = true;
      xdgOpenUsePortal = true;
      extraPortals =
        with pkgs;
        [
          xdg-desktop-portal-gtk
        ]
        ++ optional useTermFileChooser xdg-desktop-portal-termfilechooser
        ++ optional config.wayland.windowManager.hyprland.enable xdg-desktop-portal-hyprland
        ++ optional (config.wayland.windowManager.mango.enable or false) xdg-desktop-portal-wlr
        ++ optional (config.programs.plasma.enable or false) kdePackages.xdg-desktop-portal-kde;
      configPackages =
        with pkgs;
        [
          xdg-desktop-portal-gtk
        ]
        ++ optional useTermFileChooser xdg-desktop-portal-termfilechooser
        ++ optional config.wayland.windowManager.hyprland.enable xdg-desktop-portal-hyprland
        ++ optional (config.wayland.windowManager.mango.enable or false) xdg-desktop-portal-wlr
        ++ optional (config.programs.plasma.enable or false) kdePackages.plasma-workspace;
      config = {
        common = {
          default = "gtk";
        }
        // optionalAttrs useTermFileChooser {
          "org.freedesktop.impl.portal.FileChooser" = "termfilechooser";
        };

      }
      // optionalAttrs config.wayland.windowManager.hyprland.enable {
        hyprland = {
          default = [
            "hyprland"
            "gtk"
          ];
          "org.freedesktop.impl.portal.OpenURI" = "gtk";
          "org.freedesktop.impl.portal.Print" = "gtk";
        }
        // optionalAttrs useTermFileChooser {
          "org.freedesktop.impl.portal.FileChooser" = "termfilechooser";
        };
      }
      // optionalAttrs (config.wayland.windowManager.mango.enable or false) {
        mango = {
          default = "gtk";
          "org.freedesktop.impl.portal.ScreenCast" = "wlr";
          "org.freedesktop.impl.portal.ScreenShot" = "wlr";
          "org.freedesktop.impl.portal.Inhibit" = "none";
        }
        // optionalAttrs useTermFileChooser {
          "org.freedesktop.impl.portal.FileChooser" = "termfilechooser";
        };
      }
      // optionalAttrs (config.programs.plasma.enable or false) {
        KDE = {
          default = [
            "gtk"
            "kde"
          ];
        };
      };
    };
    terminal-exec = {
      enable = true;
      settings = {
        default = [ terminal.desktop ];
      };
    };
    configFile."xdg-desktop-portal-termfilechooser/config" = lib.mkIf useTermFileChooser {
      text = ''
        [filechooser]
        cmd=${config.oix.defaults.fileManager}-wrapper.sh
        default_dir=$HOME
        env=TERMCMD='${terminal.exe} ${terminal.classArg "terminal.filechooser"}'
        open_mode=suggested
        save_mode=suggested
      '';
    };
  };
}
