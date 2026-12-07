{
  lib,
  ...
}:
{
  services.openssh = {
    enable = lib.mkDefault true;
    settings = {
      KbdInteractiveAuthentication = lib.mkDefault false;
      PasswordAuthentication = lib.mkDefault false;
      PermitRootLogin = lib.mkDefault "prohibit-password";
    };
  };
}
