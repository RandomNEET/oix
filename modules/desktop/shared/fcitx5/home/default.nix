{
  osConfig,
  lib,
  pkgs,
  ...
}:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      systemd.enable = true;
      waylandFrontend = true;
      addons = with pkgs; [
        (fcitx5-rime.override {
          rimeDataPkgs = [
            rime-data
            rime-ice
          ];
        })
      ];
      settings = {
        inputMethod = {
          GroupOrder."0" = "Default";
          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "us";
            DefaultIM = "rime";
          };
          "Groups/0/Items/0".Name = "keyboard-us";
          "Groups/0/Items/1".Name = "rime";
        };
        globalOptions = {
          Behavior = {
            ActiveByDefault = false;
          };
          Hotkey = {
            EnumerateWithTriggerKeys = true;
            EnumerateSkipFirst = false;
            ModifierOnlyKeyTimeout = 250;
          };
          # active switch hotkeys
          "Hotkey/TriggerKeys" = {
            "0" = "Shift+Control_L";
            "1" = "Shift+Control_R";
          };
          "Hotkey/AltTriggerKeys"."0" = "Shift_L";
          # disable unused default hotkeys
          "Hotkey/EnumerateGroupForwardKeys" = { };
          "Hotkey/EnumerateGroupBackwardKeys" = { };
          "Hotkey/TogglePreedit" = { };
          "Hotkey/ActivateKeys" = { };
          "Hotkey/DeactivateKeys" = { };
        };
        addons = {
          # active addons
          rime.globalSection = {
            SwitchInputMethodBehavior = "Commit raw input";
          };
          quickphrase.sections.TriggerKey."0" = "Control+Shift+Q";
          # disable unused addon hotkeys
          clipboard.sections.TriggerKey = { };
          unicode.sections = {
            TriggerKey = { };
            DirectUnicodeMode = { };
          };
          keyboard.sections = {
            "Hint Trigger" = { };
            "One Time Hint Trigger" = { };
          };
        };
      };
    };
  };

  xdg = {
    dataFile = {
      "fcitx5/rime/default.custom.yaml".source = ./rime/default.custom.yaml;
      "fcitx5/rime/rime_ice.custom.yaml".source = ./rime/rime_ice.custom.yaml;
    };
    # disable autostart
    configFile."autostart/org.fcitx.Fcitx5.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Fcitx 5
      Hidden=true
    '';
  };
}
// lib.optionalAttrs (osConfig.oix.appearance.themes.enable or false) {
  stylix.targets.fcitx5.enable = true;
}
