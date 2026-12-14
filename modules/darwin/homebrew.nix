{
  environment.variables.HOMEBREW_NO_ANALYTICS = "1";

  homebrew = {
    enable = true;
    global.autoUpdate = false;
    onActivation = {
      autoUpdate = true;
      cleanup = "uninstall";
      upgrade = true;
    };

    # apps requiring /Applications installation or macos system launchdaemons
    casks = [
      "1password"
      "mullvad-vpn"
    ];
  };
}
