{
  config,
  lib,
  ...
}:
let
  inherit (lib.attrsets) optionalAttrs;
  inherit (lib.lists) optional;
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption mkOption;
  inherit (lib) types;

  cfg = config.infra.kvksServer;
  binPath = "${cfg.dataDir}/bin/kvks-server";
  stateDir = "${cfg.dataDir}/data";
in
{
  options.infra.kvksServer = {
    enable = mkEnableOption "kvks++ private hybrid leaderboard server";

    host = mkOption {
      type = types.str;
      default = "0.0.0.0";
      description = "Bind address for the kvks-server HTTP listener.";
    };

    port = mkOption {
      type = types.port;
      default = 8787;
      description = "TCP port listened on by kvks-server.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to open the server TCP port in the firewall.";
    };

    alias = mkOption {
      type = types.str;
      default = "";
      description = "Default display alias used when a client omits one.";
    };

    dataDir = mkOption {
      type = types.path;
      default = "/var/lib/kvks-server";
      description = "Root directory for the kvks-server binary, score store and optional env file.";
    };

    environmentFile = mkOption {
      type = types.path;
      default = "/var/lib/kvks-server/env";
      description = "Optional environment file providing KVKS_TOKEN or extra KVKS_* overrides.";
    };

    verbose = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to log every proxied endpoint to the systemd journal.";
    };
  };

  config = mkIf cfg.enable {
    users = {
      groups.kvks-server = { };

      users = {
        kvks-server = {
          isSystemUser = true;
          group = "kvks-server";
          home = cfg.dataDir;
          createHome = false;
        };

        april.extraGroups = [ "kvks-server" ];
      };
    };

    networking.firewall.allowedTCPPorts = optional cfg.openFirewall cfg.port;

    # setgid kvks-server so binaries and backups synced by april stay group writable
    systemd = {
      tmpfiles.rules = [
        "d ${cfg.dataDir} 2775 kvks-server kvks-server -"
        "d ${cfg.dataDir}/bin 2775 kvks-server kvks-server -"
        "d ${stateDir} 2770 kvks-server kvks-server -"
      ];

      services.kvks-server = {
        description = "kvks++ private hybrid leaderboard server";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];
        unitConfig.ConditionPathExists = binPath;

        environment = {
          KVKS_LISTEN = "${cfg.host}:${toString cfg.port}";
          KVKS_DATA = stateDir;
          SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
        }
        // optionalAttrs (cfg.alias != "") {
          KVKS_ALIAS = cfg.alias;
        }
        // optionalAttrs cfg.verbose {
          KVKS_VERBOSE = "1";
        };

        serviceConfig = {
          Type = "simple";
          User = "kvks-server";
          Group = "kvks-server";
          UMask = "0007";
          WorkingDirectory = stateDir;
          EnvironmentFile = "-${cfg.environmentFile}";
          ExecStart = binPath;
          Restart = "on-failure";
          RestartSec = 3;
          LimitNOFILE = 4096;

          NoNewPrivileges = true;
          PrivateTmp = true;
          PrivateDevices = true;
          ProtectHome = true;
          ProtectSystem = "strict";
          ReadWritePaths = [ stateDir ];
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectControlGroups = true;
          RestrictNamespaces = true;
          LockPersonality = true;
          MemoryDenyWriteExecute = true;
          RestrictRealtime = true;
          RestrictSUIDSGID = true;
          # zig resolves %iface ipv6 link local dns zones in /etc/resolv.conf via an af unix ioctl socket
          RestrictAddressFamilies = [
            "AF_INET"
            "AF_INET6"
            "AF_UNIX"
          ];
          CapabilityBoundingSet = "";
          AmbientCapabilities = "";
        };
      };
    };
  };
}
