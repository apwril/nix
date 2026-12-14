{
  _class = "nixos";

  imports = [
    ../base
    ../base/users
    ./networking
    ./programs
    ./secrets.nix
    ./services
    ./system
  ];
}
