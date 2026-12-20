let
  torrentingPort = 54821;
in
{
  services.qbittorrent = {
    enable = true;
    openFirewall = true;
    webuiPort = 10200;
    inherit torrentingPort;
  };
  # nixpkgs 的 openFirewall 仅放行 TCP 需补齐 UDP 供 uTP 和 DHT 入站
  networking.firewall.allowedUDPPorts = [ torrentingPort ];
  boot = {
    kernelModules = [ "tcp_bbr" ];
    kernel.sysctl = {
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.core.rmem_max" = 16777216;
      "net.core.wmem_max" = 16777216;
    };
  };
  systemd.services.qbittorrent = {
    after = [
      "mnt-smb.mount"
    ];
    requires = [
      "mnt-smb.mount"
    ];
  };
}
