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
            Destination = "192.168.251.0/28";
            Scope = "link";
            PreferredSource = "192.168.251.2";
            Table = 10252;
          }
          {
            Gateway = "192.168.251.1";
            GatewayOnLink = true;
            Table = 10252;
          }
        ];
        routingPolicyRules = [
          {
            # keep wireguard peer traffic in the main table
            To = "10.100.0.0/24";
            Table = "main";
            Priority = 10251;
          }
          {
            From = "192.168.251.2/32";
            Table = 10252;
            Priority = 10252;
          }
          {
            # send wireguard client traffic out eth0.2
            From = "10.100.0.0/24";
            Table = 10252;
            Priority = 10253;
          }
        ];
      };
    };
  };
}
