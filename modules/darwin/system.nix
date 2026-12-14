{
  programs.zsh.enable = true;

  # raise open file descriptor limits for openjdk and large builds
  launchd.daemons = {
    maxfiles.serviceConfig = {
      Label = "org.nixos.maxfiles";
      ProgramArguments = [
        "/bin/launchctl"
        "limit"
        "maxfiles"
        "65536"
        "524288"
      ];
      RunAtLoad = true;
    };

    # raise socket backlog and tcp auto tuning buffer ceilings
    sysctl.serviceConfig = {
      Label = "org.nixos.sysctl";
      ProgramArguments = [
        "/bin/sh"
        "-c"
        ''
          for kv in \
            kern.maxfiles=524288 \
            kern.maxfilesperproc=262144 \
            kern.ipc.somaxconn=4096 \
            kern.ipc.maxsockbuf=8388608 \
            net.inet.tcp.autorcvbufmax=8388608 \
            net.inet.tcp.autosndbufmax=8388608
          do
            /usr/sbin/sysctl -w "$kv" >/dev/null 2>&1 || true
          done
        ''
      ];
      RunAtLoad = true;
    };
  };

  system.activationScripts.postActivation.text = ''
    # keep spotlight out of the nix store volume
    /usr/bin/mdutil -i off /nix >/dev/null 2>&1 || true

    # keep spotlight out of build heavy project and cache trees
    for dir in \
      /Users/april/Documents/Projects \
      /Users/april/.cache \
      /Users/april/.cargo \
      /Users/april/.ccache \
      /Users/april/.gradle \
      /Users/april/.m2 \
      /Users/april/.npm \
      /Users/april/.local/share/nix
    do
      mkdir -p "$dir"
      chown april:staff "$dir"
      touch "$dir/.metadata_never_index"
      chown april:staff "$dir/.metadata_never_index"
    done

    # disable background wake clutter and avoid sleep during active ac builds
    /usr/bin/pmset -a powernap 0 proximitywake 0 >/dev/null 2>&1 || true
    /usr/bin/pmset -c ttyskeepawake 1 disksleep 0 >/dev/null 2>&1 || true
  '';
}
