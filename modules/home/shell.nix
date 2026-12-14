{
  lib,
  pkgs,
  self,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  jsonFormat = pkgs.formats.json { };
  jtreg = pkgs.callPackage "${self}/pkgs/jtreg.nix" { };
in
{
  home.sessionVariables = {
    CCACHE_COMPRESS = "1";
    CCACHE_COMPRESSLEVEL = "1";
    CCACHE_MAXSIZE = "20G";
    CCACHE_SLOPPINESS = "time_macros,pch_defines,include_file_mtime";
    EDITOR = "micro";
    GTEST_SOURCE = "${pkgs.gtest.src}";
    JT_HOME = "${jtreg}";
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
    VISUAL = "micro";
  }
  // lib.optionalAttrs isDarwin {
    JAVA_HOME = "${pkgs.zulu27.home}";
    JDK25_HOME = "${pkgs.jdk25.home}";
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

    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      # reuse the completion dump for 24h so new tabs start fast
      completionInit = ''
        () {
          setopt local_options extended_glob
          autoload -Uz compinit
          local dump="''${ZDOTDIR:-$HOME}/.zcompdump"
          local -a stale
          stale=( "$dump"(#qN.mh+24) )
          if [[ ! -f "$dump" ]] || (( $#stale )); then
            compinit -d "$dump"
          else
            compinit -C -d "$dump"
          fi
        }
      '';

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

      initContent = lib.mkMerge [
        (lib.mkOrder 500 ''
          ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
          ZSH_AUTOSUGGEST_MANUAL_REBIND=1
          ZSH_HIGHLIGHT_MAXLENGTH=512
        '')
        (lib.mkIf isDarwin ''
          export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
          export SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
        '')
      ];
    };
  };
}
