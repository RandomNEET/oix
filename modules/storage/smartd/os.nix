{ config, pkgs, ... }:
{
  services.smartd = {
    enable = true;
    autodetect = true;
    extraOptions = [ "--savestates=/var/lib/smartmontools/smartd." ];
    # Sun 04:00 short test / 1st 04:00 long test / skip standby 10x / alert at 70C
    defaults = {
      monitored = "-a -n standby,10,q -W 5,55,70 -s (S/../../7/04|L/../01/./04)";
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
