{
  osConfig,
  config,
  lib,
  ...
}:
let
  themesEnabled = osConfig.oix.appearance.themes.enable or false;
  colors = config.lib.stylix.colors.withHashtag;
in
{
  programs.eza = lib.mkMerge [
    {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
      colors = "auto";
      icons = "auto";
      git = true;
      extraOptions = [
        "--group-directories-first"
        "--time-style=long-iso"
        "--header"
        "--octal-permissions"
        "--hyperlink=auto"
      ];
    }
    (lib.optionalAttrs themesEnabled {
      theme = with colors; {
        colourful = true;

        filekinds = {
          normal.foreground = base05;
          directory.foreground = base0D;
          symlink.foreground = base0C;
          pipe.foreground = base0A;
          block_device.foreground = base09;
          char_device.foreground = base09;
          socket.foreground = base08;
          special.foreground = base0E;
          executable.foreground = base0B;
          mount_point.foreground = base0D;
        };

        perms = {
          user_read.foreground = base0A;
          user_write.foreground = base08;
          user_execute_file.foreground = base0B;
          user_execute_other.foreground = base0B;
          group_read.foreground = base0A;
          group_write.foreground = base08;
          group_execute.foreground = base0B;
          other_read.foreground = base0A;
          other_write.foreground = base08;
          other_execute.foreground = base0B;
          special_user_file.foreground = base0E;
          special_other.foreground = base0E;
          attribute.foreground = base04;
        };

        size = {
          major.foreground = base0B;
          minor.foreground = base0C;
          number_byte.foreground = base05;
          number_kilo.foreground = base0B;
          number_mega.foreground = base0A;
          number_giga.foreground = base09;
          number_huge.foreground = base08;
          unit_byte.foreground = base04;
          unit_kilo.foreground = base0B;
          unit_mega.foreground = base0A;
          unit_giga.foreground = base09;
          unit_huge.foreground = base08;
        };

        users = {
          user_you.foreground = base0A;
          user_root.foreground = base08;
          user_other.foreground = base0E;
          group_yours.foreground = base0A;
          group_other.foreground = base04;
          group_root.foreground = base08;
        };

        links = {
          normal.foreground = base0C;
          multi_link_file = {
            foreground = base09;
            background = "default";
          };
        };

        git = {
          new.foreground = base0B;
          modified.foreground = base0A;
          deleted.foreground = base08;
          renamed.foreground = base0C;
          typechange.foreground = base0E;
          ignored = {
            foreground = base03;
            is_dimmed = false;
          };
          conflicted.foreground = base09;
        };

        git_repo = {
          branch_main.foreground = base0B;
          branch_other.foreground = base0E;
          git_clean.foreground = base0B;
          git_dirty.foreground = base08;
        };

        security_context = {
          none.foreground = base04;
          selinux = {
            colon = {
              foreground = base03;
              is_dimmed = false;
            };
            user.foreground = base0D;
            role.foreground = base0E;
            typ.foreground = base0A;
            range.foreground = base0C;
          };
        };

        file_type = {
          image.foreground = base0E;
          video.foreground = base0E;
          music.foreground = base0C;
          lossless.foreground = base0C;
          crypto.foreground = base0B;
          document.foreground = base05;
          compressed.foreground = base08;
          temp = {
            foreground = base03;
            is_dimmed = false;
          };
          compiled.foreground = base04;
          build.foreground = base0A;
          source.foreground = base0A;
        };

        punctuation.foreground = base03;
        date.foreground = base0D;
        inode.foreground = base0E;
        blocks.foreground = base0C;
        header.foreground = base04;
        octal.foreground = base0E;
        flags.foreground = base05;
        symlink_path.foreground = base0C;
        control_char.foreground = base08;
        broken_symlink.foreground = base08;
        broken_path_overlay.foreground = base08;
      };
    })
  ];
}
