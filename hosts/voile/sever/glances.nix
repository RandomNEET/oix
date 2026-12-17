{
  services.glances = {
    enable = true;
    openFirewall = true;
    port = 61208;
    extraArgs = [
      "--webserver"
      "--bind"
      "0.0.0.0"
    ];
  };
  networking.firewall.allowedTCPPorts = [ 61208 ];
}
