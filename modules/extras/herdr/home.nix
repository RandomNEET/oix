{ osConfig, lib, ... }:
{
  programs.herdr = {
    enable = true;
    mutableSettings = true;
    settings = {
      keys = {
        prefix = "ctrl+a";
        detach = "prefix+d";
        last_pane = "prefix+a";
        split_vertical = "prefix+backslash";

        previous_tab = "prefix+shift+h";
        next_tab = "prefix+shift+l";
        swap_pane_left = "prefix+alt+h";
        swap_pane_right = "prefix+alt+l";

        workspace_picker = "prefix+s";
        settings = "prefix+comma";
        previous_agent = "prefix+p";
        next_agent = "prefix+n";
      };

      ui = {
        agent_panel_sort = "priority";
        toast.delivery = "herdr";
        prompt_new_tab_name = false;
        prompt_new_workspace_name = true;
        pane_gaps = false;
        show_agent_labels_on_pane_borders = true;
      };

      onboarding = false;
      update.version_check = false;
      remote.manage_ssh_config = false;
    };

    core = {
      enable = true;
    };
  }
  // lib.optionalAttrs (osConfig.oix.desktop.enable or false) {
    desktop = {
      enable = true;
      mutableSettings = true;
      settings = {
        updates = "off";
        telemetry = false;
      };
    };
  };

  home.shellAliases = {
    hr = "herdr";
    hrs = "herdr --session";
    hrsl = "herdr session list";
    hrsa = "herdr session attach";
    hrss = "herdr session stop";
    hrsd = "herdr session delete";
    hrsvs = "herdr server stop";
    hrr = "herdr --remote";
    hrma = "herdr machine add";
    hrml = "herdr machine list";
    hrms = "herdr machine status";
    hrmr = "herdr machine remove";
  };
}
