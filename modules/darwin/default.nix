{
  inputs,
  inputs',
  pkgs,
  self,
  self',
  ...
}:
{
  _class = "darwin";

  imports = [
    ../base
    inputs.home-manager.darwinModules.home-manager
    ./defaults.nix
    ./fonts.nix
    ./homebrew.nix
    ./packages.nix
    ./security.nix
    ./system.nix
  ];

  system.primaryUser = "april";

  users.users.april = {
    home = "/Users/april";
    shell = pkgs.zsh;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    extraSpecialArgs = {
      inherit
        inputs
        inputs'
        self
        self'
        ;
    };
    users.april = import ../home;
  };
}
