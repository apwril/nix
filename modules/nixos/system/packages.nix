{
  pkgs,
  ...
}:
{
  environment.systemPackages = builtins.attrValues {
    inherit (pkgs)
      curl
      fastfetch
      git
      vim
      wireguard-tools
      ;
  };
}
