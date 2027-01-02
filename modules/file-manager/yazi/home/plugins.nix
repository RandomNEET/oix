{
  osConfig,
  config,
  lib,
  pkgs,
}:
let
  inherit (lib) getExe optionalAttrs optionals;
  desktopEnabled = osConfig.oix.desktop.enable or false;
in
{
  plugins =
    with pkgs.yaziPlugins;
    {
      inherit
        piper
        chmod
        rsync
        mediainfo
        smart-filter
        toggle-pane
        ;
      git = {
        package = pkgs.yaziPlugins.git;
        setup = true;
        settings = {
          order = 1500;
        };
      };
      bookmarks = {
        package = pkgs.yaziPlugins.bookmarks;
        setup = true;
        settings = {
          last_directory = {
            enable = true;
            persist = false;
            mode = "dir";
          };
          persist = "all";
          desc_format = "full";
          file_pick_mode = "hover";
          custom_desc_input = false;
          show_keys = false;
          notify = {
            enable = true;
            timeout = 1;
            message = {
              new = "New bookmark '<key>' -> '<folder>'";
              delete = "Deleted bookmark in '<key>'";
              delete_all = "Deleted all bookmarks";
            };
          };
        };
      };
      full-border = {
        package = pkgs.yaziPlugins.full-border;
        setup = true;
        settings = {
          set = "rounded";
        };
      };
      # TEMPFIX: compress 0.6 uses fs.unique_name, removed in Yazi 26.9.1.
      # Remove this override once the packaged plugin uses fs.unique upstream.
      # Upstream: https://github.com/KKV9/compress.yazi/blob/main/main.lua
      compress = pkgs.yaziPlugins.compress.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace main.lua \
            --replace-fail 'fs.unique_name(Url(temp_dir))' 'fs.unique("dir", Url(temp_dir))' \
            --replace-fail 'fs.unique_name(Url(final_output_url))' 'fs.unique("file", Url(final_output_url))'
        '';
      });
    }
    // optionalAttrs config.programs.lazygit.enable {
      lazygit = pkgs.yaziPlugins.lazygit;
    }
    // optionalAttrs osConfig.services.gvfs.enable {
      gvfs = {
        package = pkgs.yaziPlugins.gvfs;
        setup = true;
      };
    }
    // optionalAttrs desktopEnabled {
      wl-clipboard = pkgs.yaziPlugins.wl-clipboard;
    };
  settings = {
    plugin = {
      prepend_previewers = [
        # piper
        {
          url = "*/";
          run = ''piper -- ${getExe pkgs.eza} -TL=3 --color=always --icons=always --group-directories-first --no-quotes "$1"'';
        }
        {
          url = "*.md";
          run = ''piper -- CLICOLOR_FORCE=1 ${getExe pkgs.glow} -w=$w -s=dark "$1"'';
        }
        {
          url = "*.csv";
          run = ''piper -- ${getExe pkgs.bat} -p --color=always "$1"'';
        }
        {
          mime = "application/sqlite3";
          run = ''piper -- ${getExe pkgs.sqlite} "$1" ".schema --indent"'';
        }
        # mediainfo
        {
          mime = "{audio,video,image}/*";
          run = "mediainfo";
        }
        {
          mime = "application/subrip";
          run = "mediainfo";
        }
        {
          mime = "application/postscript";
          run = "mediainfo";
        }
      ];
      append_previewers = [
        # piper
        {
          url = "*";
          run = ''piper -- ${getExe pkgs.hexyl} --border=none --terminal-width=$w "$1"'';
        }
      ];
      prepend_preloaders = [
        # mediainfo
        {
          mime = "{audio,video,image}/*";
          run = "mediainfo";
        }
        {
          mime = "application/subrip";
          run = "mediainfo";
        }
        {
          mime = "application/postscript";
          run = "mediainfo";
        }
      ];
      prepend_fetchers = [
        # git
        {
          id = "git";
          url = "*";
          run = "git";
          group = "git";
        }
        {
          id = "git";
          url = "*/";
          run = "git";
          group = "git";
        }
      ];
    };
  };
  keymap = {
    mgr = {
      prepend_keymap = [
        # compress
        {
          on = [
            "c"
            "a"
            "a"
          ];
          run = "plugin compress";
          desc = "Archive selected files";
        }
        {
          on = [
            "c"
            "a"
            "p"
          ];
          run = "plugin compress -p";
          desc = "Archive selected files (password)";
        }
        {
          on = [
            "c"
            "a"
            "h"
          ];
          run = "plugin compress -ph";
          desc = "Archive selected files (password+header)";
        }
        {
          on = [
            "c"
            "a"
            "l"
          ];
          run = "plugin compress -l";
          desc = "Archive selected files (compression level)";
        }
        {
          on = [
            "c"
            "a"
            "u"
          ];
          run = "plugin compress -phl";
          desc = "Archive selected files (password+header+level)";
        }
        # chmod
        {
          on = [
            "c"
            "m"
          ];
          run = "plugin chmod";
          desc = "Chmod on selected files";
        }
        # rsync
        {
          on = "R";
          run = "plugin rsync";
          desc = "Copy files using rsync";
        }
        # bookmarks
        {
          on = [ "M" ];
          run = "plugin bookmarks save";
          desc = "Save current position as a bookmark";
        }
        {
          on = [ "'" ];
          run = "plugin bookmarks jump";
          desc = "Jump to a bookmark";
        }
        {
          on = [
            "b"
            "d"
          ];
          run = "plugin bookmarks delete";
          desc = "Delete a bookmark";
        }
        {
          on = [
            "b"
            "D"
          ];
          run = "plugin bookmarks delete_all";
          desc = "Delete all bookmarks";
        }
        # smart-filter
        {
          on = "F";
          run = "plugin smart-filter";
          desc = "Smart filter";
        }
        # toggle-pane
        {
          on = "T";
          run = "plugin toggle-pane min-preview";
          desc = "Show or hide the preview pane";
        }
        {
          on = "<C-t>";
          run = "plugin toggle-pane max-preview";
          desc = "Maximize or restore the preview pane";
        }
      ]
      ++ optionals config.programs.lazygit.enable [
        # lazygit
        {
          on = [
            "g"
            "i"
          ];
          run = "plugin lazygit";
          desc = "run lazygit";
        }
      ]
      ++ optionals osConfig.services.gvfs.enable [
        # gvfs
        {
          on = [
            "g"
            "m"
          ];
          run = "plugin gvfs -- jump-to-device";
          desc = "Jump to a mounted device";
        }
        {
          on = [
            "g"
            "M"
          ];
          run = "plugin gvfs -- select-then-mount --jump";
          desc = "Mount a device and jump to it";
        }
        {
          on = [
            "g"
            "u"
          ];
          run = "plugin gvfs -- select-then-unmount";
          desc = "Unmount a device";
        }
        {
          on = [
            "g"
            "e"
          ];
          run = "plugin gvfs -- select-then-unmount --eject";
          desc = "Eject a device";
        }
      ]
      ++ optionals desktopEnabled [
        # wl-clipboard
        {
          on = "<A-y>";
          run = "plugin wl-clipboard";
          desc = "Copy to system clipboard";
        }
      ];
    };
  };
  extraPackages =
    with pkgs;
    [
      # rsync
      rsync
      # mediainfo
      mediainfo
    ]
    ++ optionals osConfig.services.gvfs.enable [
      # gvfs
      glib
    ]
    ++ optionals desktopEnabled [
      # wl-clipboard
      wl-clipboard
    ];
}
