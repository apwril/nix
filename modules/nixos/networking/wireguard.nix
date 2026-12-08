{
  config,
  lib,
  ...
}:
let
  inherit (lib.attrsets) filterAttrs optionalAttrs;
  inherit (lib.lists) optional;
  inherit (lib.modules) mkDefault mkIf;
  inherit (lib.options) mkEnableOption mkOption;
  inherit (lib) types;

  cfg = config.infra.wireguard;

  peerType = types.submodule {
    options = {
      name = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Optional peer name.";
      };

      publicKey = mkOption {
        type = types.singleLineStr;
        description = "WireGuard base64 public key for the peer.";
      };

      allowedIPs = mkOption {
        type = types.listOf types.str;
        description = "CIDR ranges routed to this peer.";
      };

      presharedKeyFile = mkOption {
        type = types.nullOr (types.either types.path types.str);
        default = null;
        description = "Path to an optional preshared key file (outside /nix/store).";
      };

      endpoint = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Optional peer host:port endpoint.";
      };

      persistentKeepalive = mkOption {
        type = types.nullOr types.ints.unsigned;
        default = null;
        description = "Optional keepalive interval in seconds.";
      };
    };
  };
in
{
  options.infra.wireguard = {
    enable = mkEnableOption "WireGuard VPN";

    interface = mkOption {
      type = types.str;
      default = "wg0";
      description = "WireGuard interface name.";
    };

    port = mkOption {
      type = types.nullOr types.port;
      default = null;
      description = "Optional UDP listen port for WireGuard.";
    };

    mtu = mkOption {
      type = types.nullOr types.ints.unsigned;
      default = null;
      description = "Optional WireGuard interface MTU.";
    };

    ips = mkOption {
      type = types.listOf types.str;
      default = [ "10.100.0.1/24" ];
      description = "IP addresses assigned to the WireGuard interface.";
    };

    privateKeyFile = mkOption {
      type = types.nullOr (types.either types.path types.str);
      default = null;
      description = "Path to the WireGuard private key file (for example via sops.secrets).";
    };

    trustInterface = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to add the WireGuard interface to networking.firewall.trustedInterfaces.";
    };

    nat = {
      enable = mkEnableOption "IPv4 NAT for WireGuard clients";

      externalInterface = mkOption {
        type = types.str;
        default = "eth0";
        description = "External interface used for NAT on outgoing WireGuard traffic.";
      };
    };

    peers = mkOption {
      type = types.listOf peerType;
      default = [ ];
      description = "WireGuard peers allowed to connect.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.privateKeyFile != null;
        message = "infra.wireguard.privateKeyFile must be set when infra.wireguard.enable is true.";
      }
    ];

    boot.kernel.sysctl."net.ipv4.ip_forward" = mkIf cfg.nat.enable (mkDefault 1);

    networking = {
      firewall = {
        allowedUDPPorts = optional (cfg.port != null) cfg.port;
        trustedInterfaces = optional cfg.trustInterface cfg.interface;
      };

      nat = mkIf cfg.nat.enable {
        enable = true;
        externalInterface = cfg.nat.externalInterface;
        internalInterfaces = [ cfg.interface ];
      };

      nftables.tables."${cfg.interface}-mss" =
        mkIf (cfg.nat.enable && config.networking.nftables.enable)
          {
            family = "inet";
            content = ''
              chain forward {
                type filter hook forward priority mangle; policy accept;
                iifname "${cfg.interface}" tcp flags syn / syn,rst tcp option maxseg size set rt mtu
                oifname "${cfg.interface}" tcp flags syn / syn,rst tcp option maxseg size set rt mtu
              }
            '';
          };

      wireguard.interfaces.${cfg.interface} = {
        inherit (cfg) ips mtu privateKeyFile;
        peers = map (peer: filterAttrs (_: v: v != null) peer) cfg.peers;
      }
      // optionalAttrs (cfg.port != null) {
        listenPort = cfg.port;
      };
    };
  };
}
