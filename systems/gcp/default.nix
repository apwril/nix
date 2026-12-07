{
  config,
  ...
}:
{
  imports = [
    ./hardware.nix
    ./network.nix
  ];

  services.caddy = {
    enable = true;
    # email = "you@example.com";
    # virtualHosts."example.com".extraConfig = ''
    #   reverse_proxy 127.0.0.1:8080
    # '';
  };

  sops = {
    defaultSopsFile = ../../secrets/gcp.yaml;
    secrets = {
      "wireguard/private-key" = { };
      "wireguard/peers/desktop-psk" = { };
    };
  };

  infra.wireguard = {
    enable = true;
    port = 51820;
    mtu = 1380;
    ips = [ "10.100.0.1/24" ];
    privateKeyFile = config.sops.secrets."wireguard/private-key".path;
    trustInterface = true;
    nat = {
      enable = true;
      externalInterface = "eth0.2";
    };
    peers = [
      {
        name = "desktop";
        publicKey = "eFEG54CyLDV5lCv2fhf/JfKKBJa9HSM3lOKO4yYDNwo=";
        presharedKeyFile = config.sops.secrets."wireguard/peers/desktop-psk".path;
        allowedIPs = [ "10.100.0.2/32" ];
      }
    ];
  };

  system.stateVersion = "26.11";
}
