{
  pkgs,
  ...
}:
{
  environment.systemPackages = builtins.attrValues {
    inherit (pkgs)
      curl
      git
      vim
      wireguard-tools
      ;
  };
}
