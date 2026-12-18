{
  config,
  ...
}:
{
  imports = [
    ./hardware.nix
  ];

  networking.networkmanager = {
    enable = true;
    unmanaged = [ "wg0" ];
    wifi.powersave = false;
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

  infra.minecraft.enable = true;
  infra.playboxPanel.enable = true;

  system.stateVersion = "26.11";
}
