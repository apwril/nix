{
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in
{
  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      user = {
        name = "aprilivy";
        email = "aivy@openjdk.org";
        signingKey = "~/.ssh/main.pub";
      };

      gpg = {
        format = "ssh";
        ssh = {
          allowedSignersFile = "~/.ssh/allowed_signers";
          program =
            if isDarwin then "/Applications/1Password.app/Contents/MacOS/op-ssh-sign" else "op-ssh-sign";
        };
      };

      commit = {
        gpgSign = true;
        verbose = true;
      };

      tag = {
        gpgSign = true;
        sort = "version:refname";
      };

      core = {
        autocrlf = "input";
        editor = "hx";
        fsmonitor = true;
        untrackedCache = true;
      };

      feature.manyFiles = true;
      init.defaultBranch = "main";
      branch.sort = "-committerdate";

      diff = {
        algorithm = "histogram";
        colorMoved = "plain";
      };

      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;

      fetch = {
        parallel = 0;
        prune = true;
        writeCommitGraph = true;
      };
      pull.rebase = true;
      push.autoSetupRemote = true;

      rebase = {
        autoSquash = true;
        autoStash = true;
        updateRefs = true;
      };

      help.autocorrect = "prompt";

      url = {
        "git@github.com:".pushInsteadOf = "https://github.com/";
        "git@codeberg.org:".pushInsteadOf = "https://codeberg.org/";
      };
    };
  };
}
