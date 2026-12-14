{
  inputs,
  lib,
  pkgsFor,
}:
let
  inherit (inputs) nix-darwin nixpkgs self;
  inherit (lib.attrsets) mapAttrs;
in
name:
{
  arch ? "x86_64",
  class ? "nixos",
  modules ? [ ],
}:
let
  isDarwin = class == "darwin";
  system = "${arch}-${if isDarwin then "darwin" else "linux"}";
  inputs' = mapAttrs (_: mapAttrs (_: v: v.${system} or v)) inputs;

  systemBuilder = if isDarwin then nix-darwin.lib.darwinSystem else nixpkgs.lib.nixosSystem;

  commonModules = modules ++ [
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

      networking.hostName = name;
    }

    {
      key = "nixos#nixpkgs";
      _file = "${__curPos.file}";

      nixpkgs.pkgs = pkgsFor.${system};
    }
  ];
in
systemBuilder {
  specialArgs = {
    inherit inputs self;
  };

  modules =
    commonModules
    ++ lib.lists.optionals (!isDarwin) [ nixpkgs.nixosModules.readOnlyPkgs ]
    ++ lib.lists.optionals isDarwin [
      {
        key = "darwin#hostname";
        _file = "${__curPos.file}";

        networking = {
          computerName = name;
          localHostName = name;
        };
      }
    ];
}
