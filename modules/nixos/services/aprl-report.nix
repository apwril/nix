{
  config,
  lib,
  pkgs,
  ...
}:
let
  monitor = "/var/lib/aprl-monitor/aprl-monitor";
  wg = config.infra.wireguard;
  names = builtins.listToAttrs (
    map (peer: {
      name = peer.publicKey;
      value = peer.name;
    }) (builtins.filter (peer: peer.name != null) wg.peers)
  );
in
{
  users.groups.aprl-status = lib.mkIf wg.enable { };
  # a dynamic user puts the preserved directory under /run/private between runs
  users.users.aprl-handshakes = lib.mkIf wg.enable {
    isSystemUser = true;
    group = "aprl-status";
  };
  systemd.timers.aprl-handshakes = lib.mkIf wg.enable {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "10s";
      OnUnitActiveSec = "30s";
      AccuracySec = "2s";
    };
  };

  # keep network administration privileges out of the reporting process
  systemd.services.aprl-handshakes = lib.mkIf wg.enable {
    description = "Read WireGuard handshake times for named peers";
    after = [ "wireguard-${wg.interface}.service" ];
    path = [
      pkgs.wireguard-tools
      pkgs.jq
    ];
    serviceConfig = {
      Type = "oneshot";
      User = "aprl-handshakes";
      RuntimeDirectory = "aprl-status";
      RuntimeDirectoryMode = "0750";
      RuntimeDirectoryPreserve = "yes";
      UMask = "0027";
      CapabilityBoundingSet = [ "CAP_NET_ADMIN" ];
      AmbientCapabilities = [ "CAP_NET_ADMIN" ];
      RestrictAddressFamilies = [
        "AF_NETLINK"
        "AF_UNIX"
      ];
      NoNewPrivileges = true;
      PrivateDevices = true;
      ProtectSystem = "strict";
      ProtectHome = true;
    };
    script = ''
      set -o pipefail
      wg show ${lib.escapeShellArg wg.interface} latest-handshakes |
        jq -Rn --argjson peers ${lib.escapeShellArg (builtins.toJSON names)} '
          [inputs | split("\t") | select($peers[.[0]] != null)
            | {name: $peers[.[0]], handshake: (.[1] | tonumber)}]
        ' > "$RUNTIME_DIRECTORY/peers.new"
      mv "$RUNTIME_DIRECTORY/peers.new" "$RUNTIME_DIRECTORY/peers.json"
    '';
  };

  systemd.services.aprl-report = {
    description = "Report host usage to dash.aprl.pet";
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      ConditionPathExists = "/etc/credstore.encrypted/aprl.report";
      ConditionFileIsExecutable = monitor;
    };
    after = [ "network-online.target" ];
    serviceConfig = {
      Restart = "always";
      RestartSec = "10s";
      DynamicUser = true;
      SupplementaryGroups = lib.optional wg.enable "aprl-status";
      LoadCredentialEncrypted = "aprl.report";
      NoNewPrivileges = true;
      PrivateTmp = true;
      PrivateDevices = true;
      ProtectHome = true;
      ProtectSystem = "strict";
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      CapabilityBoundingSet = "";
    };
    script = ''
      exec ${monitor} watch < "$CREDENTIALS_DIRECTORY/aprl.report"
    '';
  };
}
