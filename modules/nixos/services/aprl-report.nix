{ pkgs, ... }:
{
  systemd.timers.aprl-report = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "30s";
      OnUnitActiveSec = "1min";
      AccuracySec = "2s";
    };
  };

  systemd.services.aprl-report = {
    description = "Report host usage to dash.aprl.pet";
    unitConfig.ConditionPathExists = "/etc/credstore.encrypted/aprl.report";
    after = [ "network-online.target" ];
    path = [
      pkgs.coreutils
      pkgs.curl
      pkgs.gawk
    ];
    serviceConfig = {
      Type = "oneshot";
      DynamicUser = true;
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
      TimeoutStartSec = 25;
    };
    script = ''
      set -euo pipefail
      export LC_ALL=C
      # sample the aggregate counters, excluding guest time already counted as user time
      cpu=$( { head -n1 /proc/stat; sleep 1; head -n1 /proc/stat; } | awk '
        { prev = total; inactive = idle; total = $2+$3+$4+$5+$6+$7+$8+$9; idle = $5+$6 }
        END {
          if (total <= prev) exit 1
          usage = 100 * (1 - (idle - inactive) / (total - prev))
          printf "%.1f", (usage < 0 ? 0 : usage > 100 ? 100 : usage)
        }')
      memory=$(awk '
        /^MemTotal:/ { total=$2 }
        /^MemAvailable:/ { available=$2 }
        END {
          if (!total || !length(available)) exit 1
          printf "\"memory_used_mib\":%d,\"memory_total_mib\":%d", (total-available)/1024, total/1024
        }' /proc/meminfo)
      disk=$(df -Pk / | awk 'NR==2 { printf "\"disk_used_mib\":%d,\"disk_total_mib\":%d", $3/1024, $2/1024 }')
      uptime=$(cut -d. -f1 /proc/uptime)
      data=$(printf '{"cpu_percent":%s,%s,%s,"uptime_seconds":%s}' "$cpu" "$memory" "$disk" "$uptime")
      printf 'Authorization: Bearer %s\n' "$(<"$CREDENTIALS_DIRECTORY/aprl.report")" |
        curl --silent --show-error --fail --max-time 15 --header @- --json "$data" \
          --output /dev/null https://dash.aprl.pet/api/hosts/report
    '';
  };
}
