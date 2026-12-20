{
  services.glances = {
    enable = true;
    port = 61208;
    extraArgs = [
      "--webserver"
      "--bind"
      "127.0.0.1"
    ];
  };
}
