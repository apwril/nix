{
  networking = {
    useDHCP = false;
    useNetworkd = true;
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      LLMNR = false;
      MulticastDNS = false;
    };
  };

  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    netdevs."20-eth0-vlan2" = {
      netdevConfig = {
        Kind = "vlan";
        Name = "eth0.2";
        MACAddress = "42:01:c0:a8:fb:02";
        MTUBytes = "1460";
      };
      vlanConfig.Id = 2;
    };

    networks = {
      "10-eth0" = {
        matchConfig.Name = "eth0";
        vlan = [ "eth0.2" ];
        linkConfig.MTUBytes = "1460";
        networkConfig = {
          DHCP = "ipv4";
          LinkLocalAddressing = "ipv6";
          DNSDefaultRoute = true;
        };
        dhcpV4Config = {
          # higher metric than eth0.2 so internet egress uses eth0.2 while dhcp keeps metadata routes
          RouteMetric = 100;
          UseDomains = true;
          UseHostname = false;
        };
      };

      "20-eth0-vlan2" = {
        matchConfig.Name = "eth0.2";
        address = [ "192.168.251.2/32" ];
        networkConfig = {
          DHCP = "no";
          LinkLocalAddressing = "ipv6";
        };
        routes = [
          {
            Destination = "192.168.251.1/32";
            Scope = "link";
          }
          {
            Destination = "192.168.251.0/28";
            Gateway = "192.168.251.1";
            GatewayOnLink = true;
            PreferredSource = "192.168.251.2";
          }
          {
            Gateway = "192.168.251.1";
            GatewayOnLink = true;
            Metric = 50;
            PreferredSource = "192.168.251.2";
          }
        ];
      };
    };
  };
}
