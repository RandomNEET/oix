{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) optionalString;
in
{
  programs.zsh = {
    enable = true;
    defaultKeymap = "viins";
    enableCompletion = true;
    completionInit = ''
      () {
        local dump_dir="${config.xdg.cacheHome}/zsh"
        local dump="$dump_dir/zcompdump"
        local stamp="$dump_dir/zcompdump.stamp"
        local -a refs=(
          /run/current-system
          "/etc/profiles/per-user/$USER"
          "$HOME/.nix-profile"
          "${config.programs.zsh.dotDir}/.zshrc"
        )
        local -a resolved=()
        local ref
        for ref in "''${refs[@]}"; do
          resolved+=("''${ref:A}")
        done
        local sig="''${(F)resolved}"
        [[ -d "$dump_dir" ]] || mkdir -p "$dump_dir"
        autoload -U compinit
        if [[ -f "$dump" && -f "$stamp" && "$(<"$stamp")" == "$sig" ]]; then
          compinit -C -d "$dump"
        else
          rm -f -- "$dump" "$dump.zwc"
          compinit -d "$dump"
          print -r -- "$sig" >| "$stamp"
          [[ -f "$dump" ]] && zcompile "$dump"
        fi
      }
      zstyle ':completion:*' menu select
      zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
    '';
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    history = {
      path = "${config.xdg.dataHome}/zsh/history";
      append = true;
      extended = true;
      share = true;
      ignoreAllDups = true;
      ignoreDups = true;
      saveNoDups = true;
      size = 100000;
      save = 100000;
    };
    setOptions = [
      "AUTO_CD"
      "AUTO_PUSHD"
      "PUSHD_IGNORE_DUPS"
      "PUSHD_SILENT"
      "EXTENDED_GLOB"
      "GLOB_DOTS"
    ];

    initContent = lib.mkMerge [
      (lib.mkOrder 650 ''
        # Bind autosuggestions once after zvm_init
        ZSH_AUTOSUGGEST_MANUAL_REBIND=1
        # Load zsh-vi-mode before zsh-autosuggestions 700
        function zvm_config() {
          ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
          ZVM_SYSTEM_CLIPBOARD_ENABLED=true
          ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
          ZVM_VI_VISUAL_ESCAPE_BINDKEY=jk
          ZVM_VI_HIGHLIGHT_FOREGROUND=black
          ZVM_VI_HIGHLIGHT_BACKGROUND=white
        }
        source ${pkgs.zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh

        autoload -U up-line-or-beginning-search
        autoload -U down-line-or-beginning-search
        zle -N up-line-or-beginning-search
        zle -N down-line-or-beginning-search

        function zvm_after_init() {
          bindkey -M viins "^[[A" up-line-or-beginning-search
          bindkey -M vicmd "^[[A" up-line-or-beginning-search
          if [[ -n "''${terminfo[kcuu1]}" ]]; then
            bindkey -M viins "''${terminfo[kcuu1]}" up-line-or-beginning-search
            bindkey -M vicmd "''${terminfo[kcuu1]}" up-line-or-beginning-search
          fi
          bindkey -M viins "^[[B" down-line-or-beginning-search
          bindkey -M vicmd "^[[B" down-line-or-beginning-search
          if [[ -n "''${terminfo[kcud1]}" ]]; then
            bindkey -M viins "''${terminfo[kcud1]}" down-line-or-beginning-search
            bindkey -M vicmd "''${terminfo[kcud1]}" down-line-or-beginning-search
          fi

          ${optionalString config.programs.atuin.enable ''
            zvm_bindkey viins '^R' atuin-search-viins
            zvm_bindkey vicmd '/' atuin-search
          ''}
          ${optionalString (config.programs.fzf.enable && !config.programs.atuin.enable) ''
            zvm_bindkey viins '^R' fzf-history-widget
            zvm_bindkey vicmd '^R' fzf-history-widget
          ''}
          ${optionalString config.programs.television.enable ''
            zvm_bindkey viins '^T' tv-smart-autocomplete
            zvm_bindkey vicmd '^T' tv-smart-autocomplete
          ''}
          ${optionalString (config.programs.fzf.enable && !config.programs.television.enable) ''
            zvm_bindkey viins '^T' fzf-file-widget
            zvm_bindkey vicmd '^T' fzf-file-widget
          ''}
          ${optionalString config.programs.fzf.enable ''
            zvm_bindkey viins '^[c' fzf-cd-widget
            zvm_bindkey vicmd '^[c' fzf-cd-widget
          ''}
        }

        function zvm_after_lazy_keybindings() {
          zvm_bindkey vicmd 'k' up-line-or-beginning-search
          zvm_bindkey vicmd 'j' down-line-or-beginning-search
        }
      '')
      (lib.mkAfter (
        optionalString config.programs.atuin.enable ''
          ZSH_AUTOSUGGEST_STRATEGY=(history atuin)
        ''
      ))
    ];

    shellGlobalAliases = {
      G = if config.programs.ripgrep.enable then "| rg" else "| grep";
      "..." = "../..";
      "...." = "../../..";
      "....." = "../../../..";
    };
  };
}
