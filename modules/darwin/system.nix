{
  programs.zsh.enable = true;

  # raise open file descriptor limits for openjdk and large builds
  launchd.daemons.maxfiles.serviceConfig = {
    Label = "org.nixos.maxfiles";
    ProgramArguments = [
      "/bin/launchctl"
      "limit"
      "maxfiles"
      "65536"
      "200000"
    ];
    RunAtLoad = true;
  };

  system.activationScripts.postActivation.text = ''
    # keep spotlight out of build heavy project trees
    mkdir -p /Users/april/Documents/Projects
    chown april:staff /Users/april/Documents/Projects
    touch /Users/april/Documents/Projects/.metadata_never_index
    chown april:staff /Users/april/Documents/Projects/.metadata_never_index

    # disable background powernap and proximity wake clutter
    /usr/bin/pmset -a powernap 0 proximitywake 0 >/dev/null 2>&1 || true
  '';
}
