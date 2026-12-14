{
  imports = [
    ./ghostty.nix
    ./git.nix
    ./shell.nix
    ./ssh.nix
    ./vscode.nix
  ];

  home = {
    username = "april";
    stateVersion = "26.11";
  };
}
