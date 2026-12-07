{
  lib,
  ...
}:
{
  networking = {
    nftables.enable = lib.mkDefault true;

    firewall = {
      # beats the mkDefault false from google-compute-config.nix
      enable = true;
      # loose rp_filter allows policy routed multi nic and wireguard traffic
      checkReversePath = lib.mkDefault "loose";
    };
  };
}
