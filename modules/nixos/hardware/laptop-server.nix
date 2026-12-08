{
  lib,
  ...
}:
{
  boot.kernelParams = [ "consoleblank=60" ];

  hardware.enableRedistributableFirmware = lib.mkDefault true;

  services = {
    fstrim.enable = lib.mkDefault true;

    logind.settings.Login = {
      HandleLidSwitch = lib.mkDefault "ignore";
      HandleLidSwitchDocked = lib.mkDefault "ignore";
      HandleLidSwitchExternalPower = lib.mkDefault "ignore";
      IdleAction = lib.mkDefault "ignore";
    };
  };

  systemd.targets = {
    hibernate.enable = lib.mkDefault false;
    hybrid-sleep.enable = lib.mkDefault false;
    sleep.enable = lib.mkDefault false;
    suspend.enable = lib.mkDefault false;
  };
}
