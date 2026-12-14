{
  pkgs,
  ...
}:
let
  adminGroup = if pkgs.stdenv.hostPlatform.isDarwin then "@admin" else "@wheel";
in
{
  nix = {
    package = pkgs.lixPackageSets.stable.lix;
    channel.enable = false;

    gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };

    settings = {
      accept-flake-config = false;
      allowed-users = [ adminGroup ];
      auto-optimise-store = true;
      experimental-features = [
        "flakes"
        "nix-command"
      ];
      flake-registry = "";
      max-jobs = "auto";
      sandbox = pkgs.stdenv.hostPlatform.isLinux;
      trusted-users = [ adminGroup ];
      use-xdg-base-directories = true;
      warn-dirty = false;
    };
  };
}
