{
  inputs',
  pkgs,
  ...
}:
let
  brewCasks = inputs'.brew-nix.packages;

  spotify = brewCasks.spotify.overrideAttrs (oldAttrs: {
    src = pkgs.fetchurl {
      url = builtins.head oldAttrs.src.urls;
      hash = "sha256-coPpZNl5qV9DFtQqJ3snFomH3Tzj+A5jSPZWAhkQCn8=";
    };
  });
in
{
  environment.systemPackages = [
    brewCasks.discord
    brewCasks.ghostty
    brewCasks.prismlauncher
    brewCasks.shottr
    brewCasks.signal
    brewCasks.visual-studio-code
    spotify
  ]
  ++ builtins.attrValues {
    inherit (pkgs)
      # openjdk build dependencies (pairs with xcode clt)
      autoconf
      bash
      ccache
      coreutils
      diffutils
      findutils
      gawk
      gnugrep
      gnumake
      gnused
      jdk25
      pkg-config
      unzip
      zip

      # cli, dev and vpn tools
      age
      bat
      btop
      curl
      direnv
      eza
      fastfetch
      fd
      fzf
      gh
      git
      git-lfs
      helix
      jq
      ripgrep
      sops
      ssh-to-age
      starship
      wireguard-go
      wireguard-tools
      zoxide
      ;
  };
}
