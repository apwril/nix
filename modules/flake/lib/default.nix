{
  inputs,
  lib,
  pkgsFor,
}:
{
  mkHost = import ./mkhost.nix {
    inherit inputs lib pkgsFor;
  };
}
