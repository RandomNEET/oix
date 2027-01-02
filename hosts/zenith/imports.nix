{
  imports = [
    ../../modules/hardware/gpu
    ../../modules/hardware/display
    ../../modules/hardware/multimedia
    ../../modules/hardware/power
    ../../modules/hardware/bluetooth

    ../../modules/storage/impermanence
    ../../modules/storage/fstrim
    ../../modules/storage/smartd

    ../../modules/security/secure-boot
    ../../modules/security/sops
    ../../modules/security/gpg
    ../../modules/security/password-store
    ../../modules/security/firejail

    ../../modules/network/ssh
    ../../modules/network/mosh
    ../../modules/network/dae
    ../../modules/network/localsend

    ../../modules/virtualisation/libvirtd
    ../../modules/virtualisation/podman
    ../../modules/virtualisation/distrobox

    ../../modules/shell

    ../../modules/development

    ../../modules/editor/nixvim
    ../../modules/editor/helix
    ../../modules/editor/zed
    ../../modules/editor/vscode

    ../../modules/file-manager/yazi
    ../../modules/file-manager/thunar

    ../../modules/terminal/ghostty

    ../../modules/browser/qutebrowser
    ../../modules/browser/chromium
    ../../modules/browser/w3m

    ../../modules/media/mpv
    ../../modules/media/swayimg
    ../../modules/media/obs-studio
    ../../modules/media/mpd
    ../../modules/media/rmpc
    ../../modules/media/cava
    ../../modules/media/yt-dlp
    ../../modules/media/gallery-dl

    ../../modules/document/obsidian
    ../../modules/document/zathura

    ../../modules/mail/aerc
    ../../modules/mail/mbsync

    ../../modules/gaming/steam
    ../../modules/gaming/gamescope

    ../../modules/scripts/oix-init
    ../../modules/scripts/gen-diff
    ../../modules/scripts/snapper-list
    ../../modules/scripts/tlmc

    ../../modules/extras/newsboat
    ../../modules/extras/ttyper

    ../../modules/appearance/fonts
    ../../modules/appearance/themes

    ../../modules/desktop/ly
    ../../modules/desktop/hyprland
    ../../modules/desktop/niri
  ];
}
