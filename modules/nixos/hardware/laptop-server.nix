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

    # cap battery charge at ~60% for 24/7 ac operation on lenovo ideapad laptops
    udev.extraRules = ''
      ACTION=="add|change", SUBSYSTEM=="platform", DRIVER=="ideapad_acpi", ATTR{conservation_mode}="1"
    '';
  };

  systemd.targets = {
    hibernate.enable = lib.mkDefault false;
    hybrid-sleep.enable = lib.mkDefault false;
    sleep.enable = lib.mkDefault false;
    suspend.enable = lib.mkDefault false;
  };
}
