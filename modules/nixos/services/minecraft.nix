{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib.lists) optional;
  inherit (lib.meta) getExe getExe';
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption mkOption;
  inherit (lib.strings) concatStringsSep makeLibraryPath;
  inherit (lib) types;

  cfg = config.infra.minecraft;
  serverJar = "${cfg.dataDir}/server/fabric-server-launch.jar";
  stdinPath = "/run/minecraft.stdin";

  # playbox (luau), krypton (velocity openssl) and spark bundle linux .so libs
  nativeLibPath = makeLibraryPath [
    pkgs.stdenv.cc.cc.lib
    pkgs.openssl
    pkgs.zlib
  ];

  jvmFlags = [
    "-Xms${cfg.minMemory}"
    "-Xmx${cfg.maxMemory}"
    "-Djava.awt.headless=true"
    "--enable-native-access=ALL-UNNAMED"
    "-Dplaybox.gamesDir=${cfg.dataDir}/games"
    "-Dhearth.resourcePackDir=${cfg.dataDir}/resourcepack"
    "-XX:+UseG1GC"
    "-XX:+ParallelRefProcEnabled"
    "-XX:MaxGCPauseMillis=200"
    "-XX:+UnlockExperimentalVMOptions"
    "-XX:+DisableExplicitGC"
    "-XX:+AlwaysPreTouch"
    "-XX:G1NewSizePercent=30"
    "-XX:G1MaxNewSizePercent=40"
    "-XX:G1HeapRegionSize=8M"
    "-XX:G1ReservePercent=20"
    "-XX:G1HeapWastePercent=5"
    "-XX:G1MixedGCCountTarget=4"
    "-XX:InitiatingHeapOccupancyPercent=15"
    "-XX:G1MixedGCLiveThresholdPercent=90"
    "-XX:G1RSetUpdatingPauseTimePercent=5"
    "-XX:SurvivorRatio=32"
    "-XX:MaxTenuringThreshold=1"
    "-XX:+UseCompactObjectHeaders"
  ];

  stopScript = pkgs.writeShellApplication {
    name = "minecraft-stop";
    runtimeInputs = [
      pkgs.coreutils
    ];
    text = ''
      if [ -n "''${MAINPID:-}" ] && kill -0 "$MAINPID" 2>/dev/null && [ -p ${stdinPath} ]; then
        timeout 5 tee ${stdinPath} >/dev/null <<'EOF' || true
      say Server is shutting down...
      stop
      EOF
        while kill -0 "$MAINPID" 2>/dev/null; do
          sleep 1
        done
      fi
    '';
  };

  backupScript = pkgs.writeShellApplication {
    name = "minecraft-backup";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.findutils
      pkgs.gnutar
      pkgs.systemd
      pkgs.zstd
    ];
    text = ''
      timestamp="$(date +%Y%m%d-%H%M%S)"
      dest="${cfg.dataDir}/backups/backup-''${timestamp}.tar.zst"
      tmp="''${dest}.tmp"
      paused=0

      cleanup() {
        if [ "$paused" -eq 1 ] && [ -p ${stdinPath} ] && systemctl is-active --quiet minecraft.service; then
          timeout 5 tee ${stdinPath} >/dev/null <<'EOF' || true
      save-on
      EOF
        fi
        rm -f "$tmp"
      }
      trap cleanup EXIT

      if [ -p ${stdinPath} ] && systemctl is-active --quiet minecraft.service; then
        timeout 5 tee ${stdinPath} >/dev/null <<'EOF'
      save-off
      save-all flush
      EOF
        paused=1
        sleep 5
      fi

      cd "${cfg.dataDir}/server"
      targets=()
      for path in \
        world \
        server.properties \
        ops.json \
        whitelist.json \
        banned-ips.json \
        banned-players.json \
        config/axiom \
        config/cinema/config.json \
        config/cinema/screens.json \
        config/hearth \
        config/luckperms \
        config/playbox \
        config/servercore \
        config/spark \
        mods/luckperms/contexts.json \
        mods/luckperms/luckperms-h2-v2.mv.db; do
        if [ -e "$path" ]; then
          targets+=("$path")
        fi
      done

      if [ "''${#targets[@]}" -eq 0 ]; then
        exit 0
      fi

      tar_status=0
      tar --warning=no-file-changed --use-compress-program="zstd -T0 -3" -cf "$tmp" "''${targets[@]}" || tar_status=$?
      if [ "$tar_status" -gt 1 ]; then
        exit "$tar_status"
      fi

      mv "$tmp" "$dest"
      find "${cfg.dataDir}/backups" -maxdepth 1 -type f -name 'backup-*.tar.zst' -mtime +${toString cfg.backup.retentionDays} -delete
    '';
  };

  mcCmd = pkgs.writeShellApplication {
    name = "mc-cmd";
    text = ''
      if [ "$#" -eq 0 ]; then
        echo "usage: mc-cmd <command...>" >&2
        exit 1
      fi
      if [ ! -p ${stdinPath} ]; then
        echo "minecraft server is not running (${stdinPath} missing)" >&2
        exit 1
      fi
      printf '%s\n' "$*" > ${stdinPath}
    '';
  };

  mcConsole = pkgs.writeShellApplication {
    name = "mc-console";
    runtimeInputs = [
      pkgs.systemd
    ];
    text = ''
      if [ ! -p ${stdinPath} ]; then
        echo "minecraft server is not running (${stdinPath} missing)" >&2
        exit 1
      fi
      echo "attached to minecraft console (ctrl+c to detach)"
      journalctl -u minecraft.service -f -n 50 --no-hostname -o cat &
      log_pid=$!
      trap 'kill "$log_pid" 2>/dev/null || true' EXIT INT TERM
      while IFS= read -r line; do
        if [ -n "$line" ]; then
          printf '%s\n' "$line" > ${stdinPath}
        fi
      done
    '';
  };
in
{
  options.infra.minecraft = {
    enable = mkEnableOption "Fabric Minecraft server";

    port = mkOption {
      type = types.port;
      default = 25565;
      description = "TCP port opened in the firewall for the server.";
    };

    dataDir = mkOption {
      type = types.path;
      default = "/var/lib/minecraft";
      description = "Root directory for server files, games, resource pack and backups.";
    };

    minMemory = mkOption {
      type = types.str;
      default = "2G";
      description = "Initial JVM heap size passed to -Xms.";
    };

    maxMemory = mkOption {
      type = types.str;
      default = "4G";
      description = "Maximum JVM heap size passed to -Xmx.";
    };

    package = mkOption {
      type = types.package;
      default = pkgs.jdk25_headless;
      description = "Java runtime used to launch the server.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to open the server TCP port in the firewall.";
    };

    backup = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to run scheduled compressed backups of world and mod state.";
      };

      schedule = mkOption {
        type = types.str;
        default = "04:00";
        description = "systemd OnCalendar schedule for backups.";
      };

      retentionDays = mkOption {
        type = types.ints.positive;
        default = 14;
        description = "Number of days to keep backup archives.";
      };
    };
  };

  config = mkIf cfg.enable {
    users = {
      groups.minecraft = { };

      users = {
        minecraft = {
          isSystemUser = true;
          group = "minecraft";
          home = cfg.dataDir;
          createHome = false;
        };

        april.extraGroups = [ "minecraft" ];
      };
    };

    networking.firewall.allowedTCPPorts = optional cfg.openFirewall cfg.port;

    environment.systemPackages = [
      pkgs.rsync
      mcCmd
      mcConsole
    ];

    # setgid minecraft so files synced by april stay group writable for the service
    systemd = {
      tmpfiles.rules = [
        "d ${cfg.dataDir} 2775 minecraft minecraft -"
        "d ${cfg.dataDir}/.cache 0750 minecraft minecraft -"
        "d ${cfg.dataDir}/server 2775 minecraft minecraft -"
        "d ${cfg.dataDir}/games 2775 minecraft minecraft -"
        "d ${cfg.dataDir}/resourcepack 2775 minecraft minecraft -"
        "d ${cfg.dataDir}/backups 2775 minecraft minecraft -"
      ];

      sockets.minecraft = {
        description = "Minecraft server stdin pipe";
        bindsTo = [ "minecraft.service" ];
        unitConfig.ConditionPathExists = serverJar;
        socketConfig = {
          ListenFIFO = stdinPath;
          SocketUser = "minecraft";
          SocketGroup = "minecraft";
          SocketMode = "0660";
          RemoveOnStop = true;
          FlushPending = true;
        };
      };

      services = {
        minecraft = {
          description = "Fabric Minecraft server";
          requires = [ "minecraft.socket" ];
          after = [
            "network-online.target"
            "minecraft.socket"
          ];
          wants = [ "network-online.target" ];
          wantedBy = [ "multi-user.target" ];
          # stay idle until the server jar is copied over during cutover
          unitConfig.ConditionPathExists = serverJar;

          path = [
            cfg.package
            pkgs.deno
            pkgs.ffmpeg-headless
            pkgs.yt-dlp
          ];

          environment = {
            LD_LIBRARY_PATH = nativeLibPath;
            XDG_CACHE_HOME = "${cfg.dataDir}/.cache";
          };

          serviceConfig = {
            User = "minecraft";
            Group = "minecraft";
            UMask = "0007";
            WorkingDirectory = "${cfg.dataDir}/server";
            Sockets = "minecraft.socket";
            StandardInput = "socket";
            StandardOutput = "journal";
            StandardError = "journal";
            ExecStart = "${getExe' cfg.package "java"} ${concatStringsSep " " jvmFlags} -jar ${serverJar} nogui";
            ExecStop = getExe stopScript;
            Restart = "on-failure";
            RestartSec = "10s";
            TimeoutStopSec = 60;
            SuccessExitStatus = [
              0
              143
            ];
            LimitNOFILE = 65536;
            NoNewPrivileges = true;
            PrivateTmp = true;
            ProtectHome = true;
            ProtectSystem = "strict";
            ReadWritePaths = [
              cfg.dataDir
              "-${stdinPath}"
            ];
            ProtectKernelTunables = true;
            ProtectKernelModules = true;
            ProtectControlGroups = true;
          };
        };

        minecraft-backup = mkIf cfg.backup.enable {
          description = "Minecraft world and state backup";
          unitConfig.ConditionPathExists = "${cfg.dataDir}/server/world";
          serviceConfig = {
            Type = "oneshot";
            User = "minecraft";
            Group = "minecraft";
            UMask = "0007";
            ExecStart = getExe backupScript;
            NoNewPrivileges = true;
            PrivateTmp = true;
            ProtectHome = true;
            ProtectSystem = "strict";
            ReadWritePaths = [
              cfg.dataDir
              "-${stdinPath}"
            ];
            ProtectKernelTunables = true;
            ProtectKernelModules = true;
            ProtectControlGroups = true;
          };
        };
      };

      timers.minecraft-backup = mkIf cfg.backup.enable {
        description = "Daily Minecraft world and state backup";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = cfg.backup.schedule;
          Persistent = true;
        };
      };
    };
  };
}
