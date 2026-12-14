{
  programs = {
    btop = {
      enable = true;
      settings.vim_keys = true;
    };

    gh = {
      enable = true;
      settings.git_protocol = "ssh";
    };

    lazygit.enable = true;

    mpv = {
      enable = true;
      config = {
        hwdec = "auto-safe";
        profile = "high-quality";
        save-position-on-quit = true;
      };
    };

    tmux = {
      enable = true;
      baseIndex = 1;
      escapeTime = 0;
      historyLimit = 50000;
      mouse = true;
      terminal = "tmux-256color";
    };

    yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";
    };
  };
}
