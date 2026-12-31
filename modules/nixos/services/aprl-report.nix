let
  monitor = "/var/lib/aprl-monitor/aprl-monitor";
in
{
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
