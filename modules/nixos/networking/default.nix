{
  lib,
  ...
}:
{
  imports = [
    ./firewall.nix
    ./openssh.nix
    ./wireguard.nix
  ];

  boot = {
    kernelModules = [ "tcp_bbr" ];
    kernel.sysctl = {
      "net.core.default_qdisc" = lib.mkDefault "fq";
      "net.ipv4.tcp_congestion_control" = lib.mkDefault "bbr";
      "net.ipv4.tcp_mtu_probing" = lib.mkDefault 1;
    };
  };
}
