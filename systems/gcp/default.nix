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

  # uncomment once secrets/gcp.yaml exists (pass `config` into this file's args):
  #
  # sops.defaultSopsFile = ../../secrets/gcp.yaml;
  # sops.secrets."wireguard/private-key" = { };
  #
  # infra.wireguard = {
  #   enable = true;
  #   port = 51820;
  #   ips = [ "10.100.0.1/24" ];
  #   privateKeyFile = config.sops.secrets."wireguard/private-key".path;
  #   nat = {
  #     enable = true;
  #     externalInterface = "eth0";
  #   };
  #   peers = [
  #     {
  #       name = "laptop";
  #       publicKey = "<peer-public-key>";
  #       allowedIPs = [ "10.100.0.2/32" ];
  #     }
  #   ];
  # };

  system.stateVersion = "26.11";
}
