{
  config,
  ...
}:
{
  imports = [
    ./hardware.nix
    ./aprl.nix
    ./rtings.nix
  ];

  networking.networkmanager = {
    enable = true;
    unmanaged = [ "wg0" ];
    wifi = {
      powersave = false;
      scanRandMacAddress = false;
    };
    ensureProfiles = {
      environmentFiles = [ config.sops.secrets."wifi/env".path ];
      profiles.home = {
        connection = {
          id = "home";
          type = "wifi";
          autoconnect = true;
        };
        wifi = {
          mode = "infrastructure";
          ssid = "$WIFI_SSID";
          band = "a";
          bssid = "B8:8C:2B:33:A9:CD";
          powersave = 2;
        };
        wifi-security = {
          auth-alg = "open";
          key-mgmt = "wpa-psk";
          psk = "$WIFI_PSK";
        };
        ipv4.method = "auto";
        ipv6.method = "auto";
      };
    };
  };

  sops = {
    defaultSopsFile = ../../secrets/nettle.yaml;
    secrets = {
      "wifi/env" = { };
      "wireguard/private-key" = { };
      "wireguard/peers/gcp-psk" = { };
    };
  };

  infra.wireguard = {
    enable = true;
    mtu = 1380;
    ips = [ "10.100.0.4/24" ];
    privateKeyFile = config.sops.secrets."wireguard/private-key".path;
    trustInterface = true;
    peers = [
      {
        name = "gcp";
        publicKey = "6fBe4LpKQ+tQSCfm9N3YPo15rfi8iP/PV7TkpNR4r2A=";
        presharedKeyFile = config.sops.secrets."wireguard/peers/gcp-psk".path;
        endpoint = "35.214.3.20:51820";
        allowedIPs = [ "10.100.0.0/24" ];
        persistentKeepalive = 25;
      }
    ];
  };

  boot.kernel.sysctl = {
    "net.ipv4.tcp_slow_start_after_idle" = 0;
    "net.ipv4.tcp_notsent_lowat" = 16384;
    "net.ipv4.tcp_fastopen" = 3;
    "net.core.netdev_max_backlog" = 4096;
    "net.core.rmem_max" = 16777216;
    "net.core.wmem_max" = 16777216;
    "net.ipv4.tcp_rmem" = "4096 131072 16777216";
    "net.ipv4.tcp_wmem" = "4096 65536 16777216";
  };

  infra.minecraft.enable = true;
  infra.kvksServer = {
    enable = true;
    alias = "april";
  };

  system.stateVersion = "26.11";
}
