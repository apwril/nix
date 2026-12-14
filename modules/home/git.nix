{
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  signingKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINVLzKXoBVMvVQmWws3zTcROULwauF7cj+hYzEG0RJZM";
in
{
  programs.git = {
    enable = true;
    lfs.enable = true;

    signing = {
      format = "ssh";
      key = signingKey;
      signer =
        if isDarwin then "/Applications/1Password.app/Contents/MacOS/op-ssh-sign" else "op-ssh-sign";
      signByDefault = true;
    };

    ignores = [
      ".DS_Store"
      ".AppleDouble"
      ".LSOverride"
      "._*"
      ".Spotlight-V100"
      ".Trashes"
    ];

    settings = {
      user = {
        name = "April Ivy";
        email = "aivy@openjdk.org";
      };

      core = {
        autocrlf = false;
        editor = "code --wait";
        fsmonitor = true;
        untrackedCache = true;
        whitespace = "fix";
      };

      feature.manyFiles = true;
      gpg.ssh.allowedSignersFile = "~/.ssh/allowed_signers";
      url."git@github.com:".insteadOf = "https://github.com/";
      init.defaultBranch = "main";
      branch.sort = "-committerdate";

      fetch = {
        parallel = 0;
        prune = true;
        prunetags = false;
        writeCommitGraph = true;
      };

      pull.rebase = true;
      push.autoSetupRemote = true;

      rebase = {
        autoSquash = true;
        autoStash = true;
        updateRefs = true;
      };

      diff = {
        algorithm = "histogram";
        colorMoved = "default";
      };

      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;

      alias = {
        lg = "log --oneline --graph --decorate --all";
        st = "status -sb";
        undo = "reset --soft HEAD~1";
        unwip = "reset HEAD~1";
        wip = ''commit -am "wip"'';
      };
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      line-numbers = true;
      navigate = true;
      syntax-theme = "ansi";
    };
  };

  catppuccin.delta.enable = false;
}
