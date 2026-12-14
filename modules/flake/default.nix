inputs:
let
  inherit (inputs) nixpkgs self;
  inherit (nixpkgs) lib;

  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];

  # load nixpkgs once per system and share it read only across hosts
  pkgsFor = lib.attrsets.genAttrs systems (
    system:
    import nixpkgs {
      localSystem = system;
      config = import ./nixpkgs.nix;
      overlays = [ ];
    }
  );

  forAllSystems = fn: lib.attrsets.mapAttrs (_: fn) pkgsFor;

  hosts = import ../../systems;
  nixosHosts = lib.attrsets.filterAttrs (_: h: (h.class or "nixos") == "nixos") hosts;
  darwinHosts = lib.attrsets.filterAttrs (_: h: (h.class or "nixos") == "darwin") hosts;
in
{
  lib = import ./lib {
    inherit inputs lib pkgsFor;
  };

  formatter = forAllSystems (pkgs: pkgs.callPackage ./programs/formatter.nix { });

  devShells = forAllSystems (pkgs: {
    default = pkgs.callPackage ./programs/shell.nix {
      treefmt-wrapped = self.formatter.${pkgs.stdenv.hostPlatform.system};
    };
  });

  checks = forAllSystems (pkgs: import ./checks { inherit pkgs self; });

  nixosConfigurations = lib.attrsets.mapAttrs self.lib.mkHost nixosHosts;
  darwinConfigurations = lib.attrsets.mapAttrs self.lib.mkHost darwinHosts;
}
