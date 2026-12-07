{
  config,
  lib,
  ...
}:
{
  config = lib.mkIf config.services.caddy.enable {
    services.caddy.openFirewall = lib.mkDefault true;
  };
}
