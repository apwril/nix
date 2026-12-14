{
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  jsonFormat = pkgs.formats.json { };
in
{
  home.sessionVariables = {
    EDITOR = "hx";
    VISUAL = "hx";
  };

  xdg.configFile."fastfetch/config.jsonc".source = jsonFormat.generate "fastfetch-config.jsonc" {
    modules = [
      "title"
      "break"
      "os"
      "host"
      "kernel"
      "uptime"
      "packages"
      "shell"
      "display"
      "de"
      "wm"
      "wmtheme"
      "theme"
      "icons"
      "font"
      "cursor"
      "terminal"
      "terminalfont"
      "cpu"
      "gpu"
      "memory"
      "swap"
      "disk"
      "localip"
      "battery"
      "poweradapter"
      "break"
      "colors"
    ];
  };

  programs = {
    bat.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    eza = {
      enable = true;
      enableZshIntegration = true;
    };

    fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    starship = {
      enable = true;
      enableZshIntegration = true;
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      history = {
        ignoreAllDups = true;
        ignoreSpace = true;
        save = 50000;
        size = 50000;
      };

      shellAliases = {
        ll = "eza -la";
        rebuild = "sudo darwin-rebuild switch --flake github:apwril/nix#moss";
        wg-down = "sudo wg-quick down gcp";
        wg-lan = "sudo wg-quick up gcp-lan";
        wg-lan-down = "sudo wg-quick down gcp-lan";
        wg-up = "sudo wg-quick up gcp";
      };

      initContent =
        if isDarwin then
          ''
            export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
            export SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
          ''
        else
          "";
    };
  };
}
