{
  pkgs,
  ...
}:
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
      allowed-users = [ "@wheel" ];
      auto-optimise-store = true;
      experimental-features = [
        "flakes"
        "nix-command"
      ];
      flake-registry = "";
      max-jobs = "auto";
      sandbox = pkgs.stdenv.hostPlatform.isLinux;
      trusted-users = [ "@wheel" ];
      use-xdg-base-directories = true;
      warn-dirty = false;
    };
  };
}
