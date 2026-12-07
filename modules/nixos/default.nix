{
  _class = "nixos";

  imports = [
    ../base
    ./networking
    ./programs
    ./secrets.nix
    ./services
    ./system
  ];
}
