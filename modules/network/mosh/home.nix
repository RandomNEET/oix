{
  lib,
  pkgs,
  meta,
  ...
}:
{
  config = lib.mkIf (meta.platform == "home-manager") {
    # Clients need no inbound ports
    # On the server enable SSH and ensure mosh-server is in PATH for SSH sessions
    # Allow inbound SSH on TCP 22 by default and Mosh on UDP 60000-61000
    # Forward these ports if the server is behind NAT
    home.packages = with pkgs; [ mosh ];
  };
}
