{
  pkgs,
  self,
  ...
}:
let
  berkeley-mono = pkgs.callPackage "${self}/pkgs/berkeley-mono.nix" { };
in
{
  fonts.packages = [
    berkeley-mono
    pkgs.nerd-fonts.symbols-only
  ];
}
