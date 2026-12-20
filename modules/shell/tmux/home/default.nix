{
  osConfig,
  config,
  lib,
  pkgs,
  mylib,
  meta,
  ...
}:
let
  inherit (lib) optional optionalString;
  resurrectDir = "${config.xdg.stateHome}/tmux/resurrect";
  resurrectCmdFix = import ./scripts/resurrect-cmd-fix.nix { inherit pkgs resurrectDir; };
  themesEnabled = osConfig.oix.appearance.themes.enable or false;
  colors = config.lib.stylix.colors.withHashtag;
  primaryColor = mylib.theme.getThemePrimaryColor colors config.stylix.base16Scheme;
in
{
  programs = {
    tmux = {
      enable = true;
      mouse = true;
      prefix = "C-a";
      keyMode = "vi";
      clock24 = true;
      escapeTime = 10;
      focusEvents = true;
      historyLimit = 100000;
      terminal = "tmux-256color";
      secureSocket = true;
      extraConfig = ''
        # Option
        set -s set-clipboard on
        set -g allow-passthrough on
        set -ga update-environment TERM
        set -ga update-environment TERM_PROGRAM
        set -g extended-keys on
        set -g extended-keys-format csi-u
        set -g base-index 1
        set -g pane-base-index 1
        set-window-option -g pane-base-index 1
        set -g renumber-windows on
        set -g status-position bottom
        set -g allow-rename off

        # General
        bind : command-prompt
        bind C-a send-prefix
        bind C-l send-keys 'C-l'

        # Session
        bind d detach-client
        bind C-d detach-client
        bind R command-prompt -I "#S" "rename-session -- '%%'"

        # Window
        bind c new-window -c "#{pane_current_path}"
        bind C-c new-window -c "#{pane_current_path}"
        bind C new-window -c "$HOME"
        bind a last-window
        bind -r H previous-window
        bind -r L next-window
        bind -r n next-window
        bind -r N previous-window
        bind w choose-tree -Zw
        bind C-w choose-tree -Zw
        bind r command-prompt -I "#W" "rename-window -- '%%'"

        # Pane
        bind x kill-pane
        bind \\ split-window -h -c "#{pane_current_path}"
        bind '-' split-window -v -c "#{pane_current_path}"
        bind h select-pane -L
        bind j select-pane -D
        bind k select-pane -U
        bind l select-pane -R
        bind z resize-pane -Z
        bind -r M-h resize-pane -L 5
        bind -r M-j resize-pane -D 5
        bind -r M-k resize-pane -U 5
        bind -r M-l resize-pane -R 5
        bind = select-layout -E
        bind q display-panes
        bind '{' swap-pane -U
        bind '}' swap-pane -D
        bind '!' break-pane

        # Vi copy mode
        bind '[' copy-mode
        bind -T copy-mode-vi v send-keys -X begin-selection
        bind -T copy-mode-vi C-v send-keys -X rectangle-toggle
        bind -T copy-mode-vi y send-keys -X copy-selection-and-cancel
        bind -T copy-mode-vi Y send-keys -X copy-end-of-line-and-cancel
        bind ']' paste-buffer -p
      ''
      + optionalString themesEnabled ''
        # Status
        set -g status-style "fg=${colors.base05},bg=default"
        set -wg window-status-style "fg=${colors.base05},bg=default"
        set -wg window-status-current-style "fg=${primaryColor},bg=default"
        set -wg window-status-activity-style "fg=${colors.base05},bg=default"
        set -wg window-status-bell-style "fg=${colors.base00},bg=${colors.base08}"

        # Pane
        set -g pane-border-style "fg=${colors.base01}"
        set -g pane-active-border-style "fg=${primaryColor}"
        set -g display-panes-colour "${colors.base03}"
        set -g display-panes-active-colour "${primaryColor}"
        set -g display-panes-border-style "fg=${primaryColor},bg=default"

        # Tree mode
        set -wg tree-mode-border-style "fg=${primaryColor},bg=default"
        set -wg tree-mode-preview-style "fg=#{?#{||:#{&&:#{pane_format},#{pane_active}},#{&&:#{window_format},#{window_active}}},${primaryColor},${colors.base03}},bg=default"
        set -wg switch-mode-match-style "fg=${colors.base0A},bg=${colors.base02}"

        # Copy mode
        set -wg mode-style "fg=${colors.base05},bg=${colors.base02}"
        set -wg copy-mode-match-style "fg=${colors.base0A},bg=${colors.base02}"
        set -wg copy-mode-current-match-style "fg=${colors.base00},bg=${colors.base0A},bold"
        set -wg copy-mode-mark-style "fg=${colors.base00},bg=${colors.base0E}"

        # Popup
        set -g popup-style "fg=${colors.base05},bg=default"
        set -g popup-border-style "fg=${primaryColor},bg=default"

        # Menu
        set -g menu-style "fg=${colors.base05},bg=default"
        set -g menu-selected-style "fg=${primaryColor},bg=${colors.base02},bold"
        set -g menu-border-style "fg=${primaryColor},bg=default"

        # Message
        set -g message-style "fg=${colors.base05},bg=${colors.base01}"
        set -g message-command-style "fg=${colors.base05},bg=${colors.base01}"
        set -wg clock-mode-colour "${colors.base0D}"
      '';
      plugins = with pkgs.tmuxPlugins; [
        fzf-tmux-url
        {
          plugin = vim-tmux-navigator;
          extraConfig = ''
            set -g @vim_navigator_pattern '(\S+/)?g?\.?(view|l?n?vim?x?|fzf|tv)(diff)?(-wrapped)?'
          '';
        }
        {
          plugin = resurrect;
          extraConfig = ''
            set -g @resurrect-dir '${resurrectDir}'
            set -g @resurrect-hook-post-save-layout '${resurrectCmdFix}'
            set -g @resurrect-processes '
              "~nvim->nvim"
              "~hx->hx"
              "~yazi->yazi"
              lazygit btop htop
              "~man"
              less more tail top ssh
            '
            ${optionalString (config.oix.defaults.editor == "nvim") "set -g @resurrect-strategy-nvim 'session'"}
          '';
        }
        {
          plugin = tmux-floax;
          extraConfig = ''
            set -g @floax-bind 'p'
            set -g @floax-bind-menu 'P'
          ''
          + optionalString themesEnabled ''
            set -g @floax-border-color "${primaryColor}"
            set -g @floax-text-color "${colors.base0D}"
          '';
        }
        {
          plugin = dotbar;
          extraConfig = ''
            set -g @tmux-dotbar-justify left
            set -g @tmux-dotbar-left true
            set -g @tmux-dotbar-right false
            set -g @tmux-dotbar-session-position right
            set -g @tmux-dotbar-bold-current-window true
            set -g @tmux-dotbar-rounded true
            set -g @tmux-dotbar-ssh-enabled true
            set -g @tmux-dotbar-ssh-icon-only true
            set -g @tmux-dotbar-ssh-icon '󰌘'
          ''
          + optionalString themesEnabled ''
            set -g @tmux-dotbar-bg "default"
            set -g @tmux-dotbar-fg "${colors.base03}"
            set -g @tmux-dotbar-fg-current "${primaryColor}"
            set -g @tmux-dotbar-fg-session "${colors.base03}"
            set -g @tmux-dotbar-fg-prefix "${primaryColor}"
            set -g @tmux-dotbar-status-right "#{?client_prefix,#[fg=${primaryColor}]#[bg=${primaryColor}]#[fg=${colors.base00}]#[bold]#S#[default]#[fg=${primaryColor}],#[fg=${colors.base03}] #S }"
          '';
        }
      ];

      tmuxinator.enable = true;
    };

    sesh = {
      enable = true;
      enableTmuxIntegration = true;
      enableAlias = true;
      icons = true;
      tmuxKey = "s";
      settings = {
        blacklist = [ "scratch" ];
        sort_order = [
          "tmux"
          "config"
          "tmuxinator"
          "zoxide"
        ];
        session = optional (meta.flake != null) {
          name = "oix";
          path = meta.flake;
          icon = "";
        };
      };
    };
  };

  home.shellAliases = {
    # tmux
    ta = "tmux attach -t";
    tad = "tmux attach -d -t";
    tkss = "tmux kill-session -t";
    tksv = "tmux kill-server";
    tl = "tmux list-sessions";
    to = "tmux new-session -A -s";
    ts = "tmux new-session -s";
    # tmuxinator
    txs = "tmuxinator start";
    txo = "tmuxinator open";
    txn = "tmuxinator new";
    txl = "tmuxinator list";
  };
}
