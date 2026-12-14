{
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
  adminGroup = if isDarwin then "@admin" else "@wheel";
in
{
  nix = {
    package = pkgs.lixPackageSets.stable.lix;
    channel.enable = false;

    gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };

    # schedule store dedup on darwin instead of inline hardlinking on apfs
    optimise.automatic = isDarwin;

    settings = {
      accept-flake-config = false;
      allowed-users = [ adminGroup ];
      auto-optimise-store = isLinux;
      builders-use-substitutes = true;
      cores = 0;
      experimental-features = [
        "flakes"
        "nix-command"
      ];
      fallback = true;
      flake-registry = "";
      http-connections = 50;
      max-jobs = "auto";
      max-substitution-jobs = 32;
      nar-buffer-size = 134217728;
      sandbox = isLinux;
      tarball-ttl = 0;
      trusted-users = [ adminGroup ];
      use-xdg-base-directories = true;
      warn-dirty = false;
    };
  };
}
