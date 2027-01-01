{
  config,
  lib,
  ...
}:
let
  previewBots = lib.concatStringsSep "|" [
    "Bluesky"
    "cardyb"
    "Discordbot"
    "Embedly"
    "facebookexternalhit"
    "Facebot"
    "Iframely"
    "LinkedInBot"
    "meta-externalfetcher"
    "Pinterestbot"
    "redditbot"
    "SkypeUriPreview"
    "Slackbot"
    "TelegramBot"
    "Twitterbot"
    "WhatsApp"
  ];
in
{
  imports = [
    ./hardware.nix
    ./network.nix
  ];

  sops = {
    defaultSopsFile = ../../secrets/gcp.yaml;
    secrets = {
      "wireguard/private-key" = { };
      "wireguard/peers/desktop-psk" = { };
      "wireguard/peers/moss-psk" = { };
      "wireguard/peers/nettle-psk" = { };
      "wireguard/peers/thistle-psk" = { };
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
      {
        name = "thistle";
        publicKey = "kijI+Bk9Hm335bcqQkLeh+HWFovmKI+BfnlJKmifZQ4=";
        presharedKeyFile = config.sops.secrets."wireguard/peers/thistle-psk".path;
        allowedIPs = [ "10.100.0.3/32" ];
      }
      {
        name = "nettle";
        publicKey = "ehG5yxipTq4Xipgx8oRlFvVVNOpPEU07EQQBPo746Vo=";
        presharedKeyFile = config.sops.secrets."wireguard/peers/nettle-psk".path;
        allowedIPs = [ "10.100.0.4/32" ];
      }
      {
        name = "moss";
        publicKey = "vQCSASNfC1ytzDdrdod1VW0FpzSxhaMf1nPbIk4o8Bo=";
        presharedKeyFile = config.sops.secrets."wireguard/peers/moss-psk".path;
        allowedIPs = [ "10.100.0.5/32" ];
      }
    ];
  };

  services.caddy = {
    enable = true;
    virtualHosts =
      lib.genAttrs
        [
          "aprl.pet"
          "rtings.aprl.pet"
          "dash.aprl.pet"
          "dl.aprl.pet"
        ]
        (host: {
          logFormat = null;
          extraConfig =
            lib.optionalString (host != "aprl.pet") ''
              header X-Robots-Tag "noindex, nofollow"
            ''
            + lib.optionalString (host != "dl.aprl.pet") ''
              @preview {
                method GET HEAD
                header_regexp User-Agent `(?i)\b(${previewBots})\b`
              }
              header @preview Cache-Control "no-store"
              respond @preview 204
            ''
            + ''
              reverse_proxy http://10.100.0.4:3100
            '';
        });
  };

  system.stateVersion = "26.11";
}
