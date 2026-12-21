{
  config,
  lib,
  pkgs,
  ...
}:
rec {
  oix = {
    defaults = {
      editor = "nvim";
      fileManager = "yazi";
      terminal = "foot";
      browser = "qutebrowser";
    };
    desktop = {
      wallpaper = {
        dir = "${config.home.homeDirectory}/pic/wallpapers";
      };
    };
  };

  programs = {
    ssh = {
      settings = {
        "github.com" = {
          hostname = "github.com";
          user = "git";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/github-RandomNEET";
          addKeysToAgent = "yes";
        };
        "codeberg.org" = {
          hostname = "codeberg.org";
          user = "git";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/codeberg-RandomNEET";
          addKeysToAgent = "yes";
        };
        "git.defnothowl.com" = {
          hostname = "git.defnothowl.com";
          user = "forgejo";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/defnothowl-howl";
          addKeysToAgent = "yes";
        };
        zenith = {
          hostname = "zenith.local";
          user = "howl";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/zenith";
          addKeysToAgent = "yes";
        };
        voile = {
          hostname = "voile.local";
          user = "howl";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/voile";
          addKeysToAgent = "yes";
        };
        voile-ts = {
          hostname = "voile";
          user = "howl";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/voile";
          addKeysToAgent = "yes";
        };
        voile-syncer = {
          hostname = "voile.local";
          user = "syncer";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/voile-syncer";
          identitiesOnly = true;
        };
        voile-syncer-ts = {
          hostname = "voile";
          user = "syncer";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/voile-syncer";
          identitiesOnly = true;
        };
        voile-agent = {
          hostname = "127.0.0.1";
          port = 2200;
          user = "howl";
          proxyJump = "voile";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/voile";
          HostKeyAlias = "voile-agent";
        };
        voile-agent-ts = {
          hostname = "127.0.0.1";
          port = 2200;
          user = "howl";
          proxyJump = "voile-ts";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/voile";
          HostKeyAlias = "voile-agent-ts";
        };
        pi = {
          hostname = "pi.local";
          user = "howl";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/pi";
          addKeysToAgent = "yes";
        };
        pi-ts = {
          hostname = "pi";
          user = "howl";
          identityFile = "${config.xdg.configHome}/sops-nix/secrets/ssh/pi";
          addKeysToAgent = "yes";
        };
      };
    };
    git = {
      settings = {
        user = {
          name = "RandomNEET";
          email = "dev@randomneet.me";
          signingkey = "0xBFA119DF465BFBB1";
        };
        commit.gpgsign = true;
        tag.gpgSign = true;
      };
    };
    yazi = {
      keymap = {
        mgr = {
          prepend_keymap = [
            {
              on = [
                "g"
                "d"
              ];
              run = "cd ~/dls";
              desc = "Go ~/dls";
            }
            {
              on = [
                "g"
                "r"
              ];
              run = "cd ~/repo";
              desc = "Go ~/repo";
            }
          ];
        };
      };
    };
    distrobox = {
      containers = {
        arch = {
          image = "docker.io/library/archlinux:latest";
          home = "${config.home.homeDirectory}/.distrobox/arch";
          pre_init_hooks = [
            "sh /run/oix-distrobox-scripts/pacman-mirror.sh"
            "pacman-key --init"
            "pacman-key --populate archlinux"
          ];
          init_hooks = [
            "sudo -H -u ${lib.escapeShellArg config.home.username} sh /run/oix-distrobox-scripts/yay-install.sh"
          ];
        };
      };
    };
    mcp = {
      servers = {
        context7 = {
          command = lib.getExe pkgs.context7-mcp;
          env.CONTEXT7_API_KEY = {
            file = "${config.xdg.configHome}/sops-nix/secrets/mcp/context7";
          };
        };
        github = {
          command = lib.getExe pkgs.github-mcp-server;
          args = [ "stdio" ];
          env.GITHUB_PERSONAL_ACCESS_TOKEN = {
            file = "${config.xdg.configHome}/sops-nix/secrets/mcp/github";
          };
        };
      };
    };
    qutebrowser = {
      quickmarks = {
        hp = "https://homepage.defnothowl.com/";
        ld = "https://linkding.defnothowl.com/";
      };
    };
    obsidian = {
      vaults = {
        default = {
          enable = true;
          target = "doc/notes";
        };
      };
    };
    noctalia = {
      settings = {
        shell = {
          avatar_path = "${config.home.homeDirectory}/pic/avatars/weeb.jpg";
        };
      };
    };
  };
  wayland = {
    windowManager = {
      hyprland = {
        settings = {
          monitor = [
            {
              output = "desc:Chimei Innolux Corporation 0x14C9";
              mode = "1920x1080@60";
              position = "0x0";
              scale = 1.25;
            }
          ];
          workspace_rule = [
            {
              workspace = "1";
              monitor = "desc:Chimei Innolux Corporation 0x14C9";
              default = true;
            }
          ];
        };
      };
      niri = {
        settings = {
          output._args = [ "eDP-1" ];
          output.mode = "1920x1080@60.008";
          output.scale = 1.25;
        };
      };
      mango = {
        settings = {
          monitor_rule = [ "name:eDP-1,scale:1.25" ];
        };
      };
    };
  };
  services = {
    flatpak = {
      packages = [
        "com.github.tchx84.Flatseal"
        "org.localsend.localsend_app"
        "org.qbittorrent.qBittorrent"
        "org.libreoffice.LibreOffice"
        "org.torproject.torbrowser-launcher"
        "com.qq.QQ"
        "com.tencent.WeChat"
      ];
    };
    mbsync = {
      configFile = "${config.xdg.configHome}/sops-nix/secrets/email/mbsync";
      imapnotify.enable = true;
      trigger.enable = true;
    };
    mpd = {
      network = {
        listenAddress = "127.0.0.1";
        port = 6600;
        startWhenNeeded = true;
      };
      extraConfig = ''
        audio_output {
           type   "pipewire"
           name   "PipeWire Sound Server"
        }
        audio_output {
           type   "fifo"
           name   "my_fifo"
           path   "/tmp/mpd.fifo"
           format "44100:16:2"
        }
        auto_update "yes"
      '';
    };
  };
  systemd = {
    user = {
      services.mbsync = {
        Unit.After = [ "sops-nix.service" ];
      };
    };
  };
  home = {
    packages = with pkgs; [
      splayer-next
    ];
  };

  accounts = {
    email = {
      maildirBasePath = ".mail";
      accounts = {
        RandomNEET = {
          primary = true;
          maildir.path = "/neet";
          address = "neet@randomneet.me";
          userName = "neet@randomneet.me";
          passwordCommand = "cat ${config.xdg.configHome}/sops-nix/secrets/email/RandomNEET/password";
          realName = "RandomNEET";
          gpg = {
            key = "0xBFA119DF465BFBB1";
            signByDefault = true;
            encryptByDefault = false;
          };
          flavor = "migadu.com";
          aerc = {
            enable = true;
            extraAccounts = {
              default = "Inbox";
              folders-sort = "Inbox,Inbox/dev,Inbox/contact,Inbox/selfhost,Inbox/bill,Inbox/cert,Inbox/temp,Archive,Drafts,Sent,Junk,Trash";
              check-mail = "5m";
              check-mail-cmd = "touch ${config.home.homeDirectory}/${accounts.email.maildirBasePath}/.trigger && sleep 1";
            };
          };
          mbsync = {
            enable = true;
            create = "maildir";
          };
          imapnotify = {
            enable = true;
            boxes = [
              "Inbox"
              "Inbox/dev"
              "Inbox/contact"
              "Inbox/selfhost"
              "Inbox/bill"
              "Inbox/cert"
              "Inbox/temp"
            ];
            onNotify = "${pkgs.systemd}/bin/systemctl --user start mbsync.service";
          };
        };
      };
    };
  };
  xdg = {
    userDirs = {
      enable = true;
      desktop = null; # no need for wm
      documents = "${config.home.homeDirectory}/doc";
      download = "${config.home.homeDirectory}/dls";
      music = "${config.home.homeDirectory}/mus";
      pictures = "${config.home.homeDirectory}/pic";
      videos = "${config.home.homeDirectory}/vid";
      templates = "${config.home.homeDirectory}/tpl";
      publicShare = "${config.home.homeDirectory}/pub";
    };
  };

  sops = {
    secrets = {
      "ssh/github-RandomNEET".sopsFile = ./secrets.yaml;
      "ssh/codeberg-RandomNEET".sopsFile = ./secrets.yaml;
      "ssh/defnothowl-howl".sopsFile = ./secrets.yaml;
      "ssh/zenith".sopsFile = ./secrets.yaml;
      "ssh/voile".sopsFile = ./secrets.yaml;
      "ssh/voile-syncer".sopsFile = ./secrets.yaml;
      "ssh/pi".sopsFile = ./secrets.yaml;
      "mcp/context7".sopsFile = ./secrets.yaml;
      "mcp/github".sopsFile = ./secrets.yaml;
      "email/RandomNEET/password".sopsFile = ./secrets.yaml;
      "email/mbsync".sopsFile = ./secrets.yaml;
    };
  };
}
