{
  _class = "nixos";

  imports = [
    ../base
    ./networking
    ./secrets.nix
    ./services
    ./system
  ];
}
