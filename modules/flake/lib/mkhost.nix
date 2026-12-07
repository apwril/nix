{
  inputs,
  lib,
  pkgsFor,
}:
let
  inherit (inputs) nixpkgs self;
  inherit (lib.attrsets) mapAttrs;
in
name:
{
  arch ? "x86_64",
  class ? "nixos",
  modules ? [ ],
}:
let
  system = "${arch}-linux";
  inputs' = mapAttrs (_: mapAttrs (_: v: v.${system} or v)) inputs;
in
nixpkgs.lib.nixosSystem {
  specialArgs = {
    inherit inputs self;
  };

  modules = modules ++ [
    "${self}/modules/${class}/default.nix"

    {
      key = "nixos#module-args";
      _file = "${__curPos.file}";

      _module.args = {
        inherit inputs';
        self' = inputs'.self;
      };
    }

    {
      key = "nixos#hostname";
      _file = "${__curPos.file}";

      networking.hostName = lib.mkDefault name;
    }

    {
      key = "nixos#nixpkgs";
      _file = "${__curPos.file}";

      nixpkgs.pkgs = pkgsFor.${system};
    }

    nixpkgs.nixosModules.readOnlyPkgs
  ];
}
