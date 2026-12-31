let
  monitor = "/var/lib/aprl-monitor/aprl-monitor";
in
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
    unitConfig = {
      ConditionPathExists = "/etc/credstore.encrypted/aprl.report";
      ConditionFileIsExecutable = monitor;
    };
    after = [ "network-online.target" ];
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
      exec ${monitor} report < "$CREDENTIALS_DIRECTORY/aprl.report"
    '';
  };
}
