{
  pkgs,
  meta,
  lib,
  ...
}:
let
  agentContext = lib.mkForce (
    builtins.readFile ../../../../modules/ai/shared/context.md
    + ''

      ## voile-agent 虚拟机

      - 禁止遍历 `/nix/store`，包括在其根目录使用通配符、递归搜索或列出全部条目
      - `/nix/store/*/bin/...` 等通配符会在管道执行前由 shell 展开，可能耗尽内存，接 `head` 也无法避免
      - 优先使用 `command -v`、`readlink -f` 或 `nix eval --raw` 定位目标，只访问已确定的具体路径
    ''
  );
in
{
  imports = [
    ../../../../modules/core/home/options.nix
    ../../../../modules/core/home/defaults.nix
  ];

  oix = {
    defaults = {
      editor = "nvim";
    };
  };
  programs = {
    antigravity-cli.context.AGENTS = agentContext;
    claude-code.context = agentContext;
    codex.context = agentContext;
    opencode.context = agentContext;
    pi-coding-agent.context = agentContext;
    git.ignores = [
      ".tmuxinator.yml"
      ".tmuxinator.yaml"
    ];
    home-manager.enable = true;
    zsh.envExtra = ''
      export DISPLAY=:99
      export XAUTHORITY="$XDG_RUNTIME_DIR/agent.Xauthority"
    '';
  };
  systemd.user.services.xvfb = {
    Unit.Description = "Virtual X server for the agent clipboard";
    Service = {
      ExecStart = pkgs.writeShellScript "start-xvfb" ''
        set -eu
        umask 077
        auth="$XDG_RUNTIME_DIR/agent.Xauthority"
        ${pkgs.coreutils}/bin/touch "$auth"
        ${pkgs.xauth}/bin/xauth -f "$auth" add :99 . "$(${pkgs.util-linux}/bin/mcookie)"
        # 避免常见截图触发 xclip 的 INCR 分块传输
        exec ${pkgs.xvfb}/bin/Xvfb :99 -screen 0 640x480x24 -maxbigreqsize 127 -nolisten tcp -auth "$auth"
      '';
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
  home = {
    packages = with pkgs; [
      deepseek-harness
      xclip
      (writeShellApplication {
        name = "clip-png";
        runtimeInputs = [
          coreutils
          systemd
        ];
        text = ''
          image=$(mktemp "$XDG_RUNTIME_DIR/clipboard.XXXXXXXX")
          trap 'rm -f "$image"' EXIT
          cat > "$image"
          if [[ $(od -An -tx1 -N8 "$image") != " 89 50 4e 47 0d 0a 1a 0a" ]]; then
            echo "Expected PNG data on stdin" >&2
            exit 1
          fi

          systemd-run --user --quiet --collect --service-type=exec \
            --setenv=DISPLAY=:99 --setenv=XAUTHORITY="$XDG_RUNTIME_DIR/agent.Xauthority" \
            --property="StandardInput=file:$image" \
            ${xclip}/bin/xclip -quiet -selection clipboard -in -target image/png
        '';
      })
    ];
    preferXdgDirectories = true;
    username = "howl";
    homeDirectory = "/home/howl";
    stateVersion = meta.stateVersion;
  };
  xdg = {
    enable = true;
  };
}
