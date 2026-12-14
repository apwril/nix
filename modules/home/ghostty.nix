{
  programs.ghostty = {
    enable = true;
    # installed as a native macos app via brew-nix
    package = null;
    enableZshIntegration = true;

    settings = {
      auto-update = "off";
      confirm-close-surface = false;
      font-family = "BerkeleyMono Nerd Font";
      font-size = 13;
      macos-option-as-alt = true;
      macos-titlebar-style = "tabs";
      mouse-hide-while-typing = true;
      scrollback-limit = 10000000;
      window-padding-x = 8;
      window-padding-y = 6;
    };
  };
}
