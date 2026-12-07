{
  pkgs,
  self,
}:
{
  formatting = pkgs.callPackage ./formatting.nix { inherit self; };
}
