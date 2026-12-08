{
  description = "april's nixos configuration";

  outputs = inputs: import ./modules/flake inputs;

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";

    comin = {
      url = "github:nlewo/comin";
      inputs = {
        flake-compat.follows = "";
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "";
      };
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
