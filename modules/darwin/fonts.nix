{
  pkgs,
  self,
  ...
}:
let
  berkeley-mono = pkgs.callPackage "${self}/pkgs/berkeley-mono.nix" { };
  berkeley-mono-nerd = pkgs.callPackage "${self}/pkgs/berkeley-mono-nerd.nix" {
    inherit berkeley-mono;
  };
in
{
  fonts.packages = [
    berkeley-mono
    berkeley-mono-nerd
    pkgs.nerd-fonts.symbols-only
  ];
}
