{
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.comin.nixosModules.comin
  ];

  services.comin = {
    enable = lib.mkDefault true;
    buildAttemptsLimit = lib.mkDefault 3;
    buildRetryTimer = lib.mkDefault 60;
    exporter.listen_address = lib.mkDefault "127.0.0.1";
    remotes = lib.mkDefault [
      {
        name = "origin";
        url = "https://github.com/apwril/nix.git";
        branches.main.name = "main";
        poller.period = 60;
      }
    ];
  };
}
