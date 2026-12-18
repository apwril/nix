{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib.meta) getExe;
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption mkOption;
  inherit (lib) types;

  cfg = config.infra.playboxPanel;
  entryPoint = "${cfg.minecraftDataDir}/panel/build/index.js";
in
{
  options.infra.playboxPanel = {
    enable = mkEnableOption "Playbox orchestrator web panel";

    port = mkOption {
      type = types.port;
      default = 3100;
      description = "TCP port listened on by the SvelteKit Node server (reached via WireGuard from gcp Caddy).";
    };

    host = mkOption {
      type = types.str;
      default = "0.0.0.0";
      description = "Bind address for the SvelteKit Node server.";
    };

    origin = mkOption {
      type = types.str;
      default = "https://toys.aprl.pet";
      description = "Public origin URL used for SvelteKit CSRF and Discord OAuth redirects.";
    };

    dataDir = mkOption {
      type = types.path;
      default = "/var/lib/playbox-panel";
      description = "State directory storing the panel SQLite database and optional env file.";
    };

    minecraftDataDir = mkOption {
      type = types.path;
      default = "/var/lib/minecraft";
      description = "Root Minecraft data directory shared with minecraft.service.";
    };

    environmentFile = mkOption {
      type = types.path;
      default = "/var/lib/playbox-panel/env";
      description = "Environment file providing DISCORD_CLIENT_ID, DISCORD_CLIENT_SECRET and SESSION_SECRET.";
    };

    package = mkOption {
      type = types.package;
      default = pkgs.nodejs_24;
      description = "Node.js 24+ runtime with built-in node:sqlite.";
    };
  };

  config = mkIf cfg.enable {
    security.polkit = {
      enable = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (
            action.id == "org.freedesktop.systemd1.manage-units" &&
            subject.user == "playbox-panel" &&
            (
              (action.lookup("unit") == "minecraft.service" &&
                (action.lookup("verb") == "start" ||
                 action.lookup("verb") == "stop" ||
                 action.lookup("verb") == "restart")) ||
              (action.lookup("unit") == "minecraft-backup.service" &&
                action.lookup("verb") == "start")
            )
          ) {
            return polkit.Result.YES;
          }
        });
      '';
    };

    users = {
      groups.minecraft = { };

      users.playbox-panel = {
        isSystemUser = true;
        group = "minecraft";
        extraGroups = [ "systemd-journal" ];
        home = cfg.dataDir;
        createHome = false;
      };
    };

    systemd = {
      tmpfiles.rules = [
        "d ${cfg.dataDir} 0750 playbox-panel minecraft -"
        "d ${cfg.minecraftDataDir}/panel 2775 april minecraft -"
      ];

      services.playbox-panel = {
        description = "Playbox Minecraft orchestrator and web panel";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];
        unitConfig.ConditionPathExists = entryPoint;

        path = [
          cfg.package
          pkgs.systemd
          pkgs.coreutils
        ];

        environment = {
          NODE_ENV = "production";
          HOST = cfg.host;
          PORT = toString cfg.port;
          ORIGIN = cfg.origin;
          PANEL_DATA_DIR = cfg.dataDir;
          MC_ROOT = cfg.minecraftDataDir;
          USE_SUDO_SYSTEMCTL = "false";
        };

        serviceConfig = {
          Type = "simple";
          User = "playbox-panel";
          Group = "minecraft";
          UMask = "0002";
          WorkingDirectory = "${cfg.minecraftDataDir}/panel";
          EnvironmentFile = "-${cfg.environmentFile}";
          ExecStart = "${getExe cfg.package} ${entryPoint}";
          Restart = "on-failure";
          RestartSec = 5;

          NoNewPrivileges = true;
          PrivateTmp = true;
          ProtectHome = true;
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectControlGroups = true;
          ProtectSystem = "strict";
          ReadWritePaths = [
            cfg.dataDir
            cfg.minecraftDataDir
            "/run"
          ];
        };
      };
    };
  };
}
