{
  environment.variables = {
    HOMEBREW_NO_ANALYTICS = "1";
    HOMEBREW_NO_ENV_HINTS = "1";
  };

  homebrew = {
    enable = true;
    global.autoUpdate = false;
    onActivation = {
      autoUpdate = true;
      cleanup = "uninstall";
      upgrade = true;
    };

    # apps needing /Applications, system daemons or native self updaters
    casks = [
      "1password"
      "github"
      "google-chrome"
      "mullvad-vpn"
      "visual-studio-code"
    ];
  };
}
