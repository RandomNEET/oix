{ config, pkgs, ... }:
{
  services.smartd = {
    enable = true;
    autodetect = true;
    extraOptions = [ "--savestates=/var/lib/smartmontools/smartd." ];
    defaults = {
      # Skip up to 10 standby checks / log at 55C / alert at 70C
      # Short test Sun 04:00 / long test 1st 04:00
      monitored = "-a -n standby,10,q -W 0,55,70 -s (S/../../7/04|L/../01/./04)";
    };
    notifications = {
      wall.enable = true;
      x11.enable = config.services.xserver.enable;
      systembus-notify.enable = config.oix.desktop.enable or false;
    };
  };

  systemd.services.smartd = {
    serviceConfig.StateDirectory = "smartmontools";
  };

  environment.systemPackages = with pkgs; [
    smartmontools
    nvme-cli
  ];
}
