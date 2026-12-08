{
  lib,
  ...
}:
{
  imports = [
    ./packages.nix
    ./zram.nix
  ];

  boot.tmp.cleanOnBoot = lib.mkDefault true;

  documentation = {
    doc.enable = lib.mkDefault false;
    info.enable = lib.mkDefault false;
    nixos.enable = lib.mkDefault false;
  };

  services.journald.settings.Journal = {
    MaxRetentionSec = lib.mkDefault "14day";
    SystemMaxUse = lib.mkDefault "200M";
  };
}
