{
  inputs',
  pkgs,
  self,
  ...
}:
let
  brewCasks = inputs'.brew-nix.packages;
  jtreg = pkgs.callPackage "${self}/pkgs/jtreg.nix" { };

  # brew-nix unpackers leave appledouble (._*) and 7z xattr sidecar files inside some
  # app bundles, breaking apple's sealed code signature
  github = brewCasks.github.overrideAttrs (old: {
    installPhase = (old.installPhase or "") + ''
      find "$out/Applications" -name '._*' -delete
    '';
  });

  shottr = brewCasks.shottr.overrideAttrs (old: {
    installPhase = (old.installPhase or "") + ''
      find "$out/Applications" -name '*:com.dropbox.attrs' -delete
    '';
  });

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
    github
    brewCasks.prismlauncher
    shottr
    brewCasks.signal
    brewCasks.visual-studio-code
    jtreg
    pkgs.llvmPackages.clang-tools
    spotify
  ]
  ++ builtins.attrValues {
    inherit (pkgs)
      # openjdk build, test, docs and profiling stack (pairs with xcode clt)
      ant
      async-profiler
      autoconf
      automake
      bash
      capstone
      ccache
      coreutils
      diffutils
      findutils
      gawk
      gnum4
      gnugrep
      gnumake
      gnused
      gradle
      graphviz
      gtest
      html-tidy
      libtool
      maven
      pandoc
      perl
      pkg-config
      unzip
      zip
      zulu27

      # zig, rust, c/c++, python, typescript and nix toolchains
      basedpyright
      bear
      biome
      bun
      cargo
      cargo-nextest
      clippy
      cmake
      deadnix
      meson
      ninja
      nixd
      nixfmt
      nodejs
      pnpm
      python3
      ruff
      rust-analyzer
      rustc
      rustfmt
      statix
      ty
      typescript
      typescript-language-server
      uv
      zig
      zls

      # media, networking and general cli tools
      age
      curl
      dnsutils
      dust
      fastfetch
      fd
      ffmpeg
      git
      git-lfs
      hyperfine
      imagemagick
      jq
      mtr
      p7zip
      procs
      ripgrep
      sd
      sops
      ssh-to-age
      tokei
      tree
      wget
      wireguard-go
      wireguard-tools
      xh
      yq-go
      yt-dlp
      ;
  };
}
