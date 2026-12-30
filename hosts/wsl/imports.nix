{
  imports = [
    ../../modules/security/sops
    ../../modules/security/gpg
    ../../modules/security/password-store

    ../../modules/network/ssh
    ../../modules/network/mosh

    ../../modules/virtualisation/podman

    ../../modules/shell
    ../../modules/development

    ../../modules/editor/nixvim

    ../../modules/file-manager/yazi

    ../../modules/ai/antigravity-cli
    ../../modules/ai/claude-code
    ../../modules/ai/codex
    ../../modules/ai/opencode
    ../../modules/ai/pi-coding-agent

    ../../modules/scripts/oix-init
    ../../modules/scripts/gen-diff
    ../../modules/scripts/nix-daemon-proxy

    ../../modules/extras/newsboat
    ../../modules/extras/ttyper

    ../../modules/appearance/themes
  ];
}
