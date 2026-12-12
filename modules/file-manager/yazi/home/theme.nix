{
  osConfig,
  config,
  lib,
  mylib,
}:
let
  themesEnabled = osConfig.oix.appearance.themes.enable or false;
  colors = config.lib.stylix.colors.withHashtag;
  primaryColor = mylib.theme.getThemePrimaryColor colors config.stylix.base16Scheme;

  mkDir = name: text: {
    inherit name text;
  };
  mkCond = cond: text: fg: {
    "if" = cond;
    inherit text fg;
  };

  customDirs = [
    (mkDir "oix" "")
    (mkDir "tmp" "󰪺")
    (mkDir "repo" "")
    (mkDir "misc" "󰮍")
  ];
in
lib.optionalAttrs themesEnabled (
  with colors;
  {
    app.overall = { };

    mgr = {
      cwd = {
        fg = base0C;
        bold = true;
      };

      find_keyword = {
        fg = base0A;
        bold = true;
        italic = true;
        underline = true;
      };
      find_position = {
        fg = primaryColor;
        bg = "reset";
        bold = true;
        italic = true;
      };

      symlink_target = {
        fg = base04;
        italic = true;
      };

      marker_copied = {
        fg = base0B;
        bg = base0B;
      };
      marker_cut = {
        fg = base08;
        bg = base08;
      };
      marker_marked = {
        fg = base0C;
        bg = base0C;
      };
      marker_selected = {
        fg = base0A;
        bg = base0A;
      };

      count_copied = {
        fg = base00;
        bg = base0B;
      };
      count_cut = {
        fg = base00;
        bg = base08;
      };
      count_selected = {
        fg = base00;
        bg = base0A;
      };

      border_symbol = "│";
      border_style.fg = base03;
    }
    // lib.optionalAttrs (config.programs.bat.themes ? base16-stylix) {
      syntect_theme = config.programs.bat.themes.base16-stylix.src;
    };

    tabs = {
      active = {
        fg = base00;
        bg = primaryColor;
        bold = true;
      };
      inactive = {
        fg = primaryColor;
        bg = base01;
      };
    };

    mode = {
      normal_main = {
        fg = base00;
        bg = primaryColor;
        bold = true;
      };
      normal_alt = {
        fg = primaryColor;
        bg = base01;
      };

      select_main = {
        fg = base00;
        bg = base0B;
        bold = true;
      };
      select_alt = {
        fg = base0B;
        bg = base01;
      };

      unset_main = {
        fg = base00;
        bg = base0F;
        bold = true;
      };
      unset_alt = {
        fg = base0F;
        bg = base01;
      };
    };

    indicator = {
      parent.bg = base01;
      current = {
        bg = base02;
        bold = true;
      };
      preview.bg = base01;
    };

    status = {
      overall = { };

      perm_sep.fg = base03;
      perm_type.fg = base0D;
      perm_read.fg = base0A;
      perm_write.fg = base08;
      perm_exec.fg = base0B;

      progress_label = {
        fg = base05;
        bold = true;
      };
      progress_normal = {
        fg = base0B;
        bg = base01;
      };
      progress_error = {
        fg = base0A;
        bg = base08;
      };
    };

    which = {
      border.fg = primaryColor;
      mask = { };
      cand.fg = base0C;
      rest.fg = base03;
      desc.fg = base05;
      separator = "  ";
      separator_style.fg = base03;
    };

    confirm = {
      border.fg = primaryColor;
      title = {
        fg = primaryColor;
        bold = true;
      };
      body.fg = base05;
      list.fg = base05;
      btn_yes = {
        fg = base00;
        bg = primaryColor;
        bold = true;
      };
      btn_no.fg = base05;
    };

    spot = {
      border.fg = primaryColor;
      title = {
        fg = primaryColor;
        bold = true;
      };
      tbl_col.fg = base0C;
      tbl_cell = {
        fg = primaryColor;
        bg = base02;
        bold = true;
      };
    };

    notify = {
      title_info.fg = base0B;
      title_warn.fg = base0A;
      title_error.fg = base08;
    };

    pick = {
      border.fg = primaryColor;
      active = {
        fg = primaryColor;
        bold = true;
      };
      inactive.fg = base05;
    };

    input = {
      border.fg = primaryColor;
      title.fg = primaryColor;
      value.fg = base05;
      selected.bg = base02;
    };

    cmp = {
      border.fg = primaryColor;
      active = {
        fg = primaryColor;
        bg = base02;
        bold = true;
      };
      inactive.fg = base05;
    };

    tasks = {
      border.fg = primaryColor;
      title.fg = primaryColor;
      hovered = {
        fg = primaryColor;
        bg = base02;
        bold = true;
      };
    };

    help = {
      border.fg = primaryColor;
      chord.fg = base0C;
      action.fg = base05;
      hovered = {
        fg = base00;
        bg = primaryColor;
        bold = true;
      };
    };

    filetype.rules = [
      # image
      {
        mime = "**/image/*";
        fg = base0C;
      }
      # media
      {
        mime = "**/{audio,video}/*";
        fg = base0A;
      }
      # archive
      {
        mime = "**/application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
        fg = base0E;
      }
      # document
      {
        mime = "**/application/{pdf,doc,rtf}";
        fg = base0B;
      }
      # virtual file system
      {
        mime = "vfs/{absent,stale}";
        fg = base03;
      }
      # special files
      {
        url = "*";
        is = "orphan";
        fg = base00;
        bg = base08;
      }
      {
        url = "*";
        is = "exec";
        fg = base0B;
      }
      # dummy files
      {
        url = "*";
        is = "dummy";
        fg = base00;
        bg = base08;
      }
      {
        url = "*/";
        is = "dummy";
        fg = base00;
        bg = base08;
      }
      # fallback
      {
        url = "*/";
        fg = base0D;
        bold = true;
      }
      {
        url = "*";
        fg = base05;
      }
    ];
  }
)
// {
  icon =
    lib.optionalAttrs themesEnabled (
      with colors;
      {
        dirs = [
          (mkDir ".config" "")
          (mkDir ".git" "")
          (mkDir ".github" "")
          (mkDir ".npm" "")
          (mkDir "Desktop" "")
          (mkDir "Development" "")
          (mkDir "Documents" "")
          (mkDir "Downloads" "")
          (mkDir "Library" "")
          (mkDir "Movies" "")
          (mkDir "Music" "")
          (mkDir "Pictures" "")
          (mkDir "Public" "")
          (mkDir "Videos" "")
        ];
        conds = [
          # special files
          (mkCond "orphan" "" base05)
          (mkCond "link" "" base04)
          (mkCond "block" "" base0A)
          (mkCond "char" "" base0A)
          (mkCond "fifo" "" base0A)
          (mkCond "sock" "" base0A)
          (mkCond "sticky" "" base0A)
          (mkCond "dummy" "" base08)
          # fallback
          (mkCond "dir" "" base0D)
          (mkCond "exec" "" base0B)
          (mkCond "!dir" "" base05)
        ];
      }
    )
    // {
      prepend_dirs =
        lib.concatLists (
          lib.mapAttrsToList
            (
              key: text:
              lib.optional (
                !(builtins.elem (config.xdg.userDirs.${key} or null) [
                  null
                  ""
                  "$HOME"
                  (config.home.homeDirectory or "")
                ])
              ) (mkDir (builtins.baseNameOf config.xdg.userDirs.${key}) text)
            )
            {
              desktop = "";
              documents = "󱔗";
              download = "";
              music = "";
              pictures = "";
              publicShare = "";
              templates = "";
              videos = "";
            }
        )
        ++ customDirs;
    };
}
