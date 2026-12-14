{
  inputs,
  ...
}:
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
    ./ghostty.nix
    ./git.nix
    ./micro.nix
    ./shell.nix
    ./ssh.nix
    ./starship.nix
    ./tools.nix
    ./vscode.nix
  ];

  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "mocha";
    accent = "mauve";
  };

  home = {
    username = "april";
    stateVersion = "26.11";
  };
}
