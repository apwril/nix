{
  system.defaults = {
    LaunchServices.LSQuarantine = false;

    NSGlobalDomain = {
      AppleKeyboardUIMode = 3;
      AppleMeasurementUnits = "Centimeters";
      AppleMetricUnits = 1;
      ApplePressAndHoldEnabled = false;
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;
      AppleTemperatureUnit = "Celsius";
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticInlinePredictionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      NSAutomaticWindowAnimationsEnabled = false;
      NSDocumentSaveNewDocumentsToCloud = false;
      NSNavPanelExpandedStateForSaveMode = true;
      NSNavPanelExpandedStateForSaveMode2 = true;
      NSUseAnimatedFocusRing = false;
      NSWindowResizeTime = 0.001;
      NSWindowShouldDragOnGesture = true;
      PMPrintingExpandedStateForPrint = true;
      PMPrintingExpandedStateForPrint2 = true;
      "com.apple.springing.delay" = 0.0;
      "com.apple.springing.enabled" = true;
    };

    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.0;
      expose-animation-duration = 0.0;
      launchanim = false;
      magnification = false;
      minimize-to-application = true;
      mru-spaces = false;
      persistent-apps = [
        "/Applications/Nix Apps/Ghostty.app"
        "/Applications/Google Chrome.app"
        "/Applications/Nix Apps/Visual Studio Code.app"
        "/Applications/Nix Apps/GitHub Desktop.app"
        "/Applications/1Password.app"
        "/Applications/Nix Apps/Discord.app"
        "/Applications/Nix Apps/Signal.app"
        "/Applications/Nix Apps/Spotify.app"
        "/Applications/Nix Apps/Prism Launcher.app"
      ];
      persistent-others = [ ];
      show-recents = false;
      tilesize = 68;
      wvous-br-corner = 1;
    };

    finder = {
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;
      CreateDesktop = false;
      FXDefaultSearchScope = "SCcf";
      FXEnableExtensionChangeWarning = false;
      FXPreferredViewStyle = "Nlsv";
      FXRemoveOldTrashItems = true;
      NewWindowTarget = "Home";
      QuitMenuItem = true;
      ShowExternalHardDrivesOnDesktop = false;
      ShowHardDrivesOnDesktop = false;
      ShowMountedServersOnDesktop = false;
      ShowPathbar = true;
      ShowRemovableMediaOnDesktop = false;
      ShowStatusBar = true;
      _FXEnableColumnAutoSizing = true;
      _FXShowPosixPathInTitle = true;
      _FXSortFoldersFirst = true;
      _FXSortFoldersFirstOnDesktop = true;
    };

    trackpad = {
      Clicking = true;
      TrackpadRightClick = true;
    };

    CustomUserPreferences = {
      NSGlobalDomain = {
        NSAutomaticTextCompletionEnabled = false;
        QLPanelAnimationDuration = 0;
        WebAutomaticSpellingCorrectionEnabled = false;
      };
      "com.apple.AdLib" = {
        allowApplePersonalizedAdvertising = false;
      };
      "com.apple.CrashReporter" = {
        DialogType = "none";
      };
      "com.apple.Siri" = {
        StatusMenuVisible = false;
        UserHasDeclinedEnable = true;
        VoiceTriggerUserEnabled = false;
      };
      "com.apple.TimeMachine" = {
        DoNotOfferNewDisksForBackup = true;
      };
      "com.apple.WindowManager" = {
        EnableStandardClickToShowDesktop = false;
        EnableTiledWindowMargins = false;
        GloballyEnabled = false;
      };
      "com.apple.assistant.support" = {
        "Assistant Enabled" = false;
        "Search Queries Data Sharing Status" = 2;
      };
      "com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
      "com.apple.dock" = {
        springboard-hide-duration = 0;
        springboard-page-duration = 0;
        springboard-show-duration = 0;
      };
      "com.apple.finder" = {
        DisableAllAnimations = true;
        OpenWindowForNewRemovableDisk = false;
        ShowRecentTags = false;
        WarnOnEmptyTrash = false;
      };
      "com.apple.frameworks.diskimages" = {
        skip-verify = true;
        skip-verify-locked = true;
        skip-verify-remote = true;
      };
      "com.apple.lookup.shared" = {
        LookupSuggestionsDisabled = true;
      };
      "com.apple.screencapture" = {
        disable-shadow = true;
        type = "png";
      };
      "com.apple.spotlight" = {
        orderedItems = [
          {
            enabled = true;
            name = "APPLICATIONS";
          }
          {
            enabled = true;
            name = "SYSTEM_PREFS";
          }
          {
            enabled = true;
            name = "CALCULATOR";
          }
          {
            enabled = true;
            name = "CONVERSION";
          }
          {
            enabled = true;
            name = "DIRECTORIES";
          }
          {
            enabled = true;
            name = "DOCUMENTS";
          }
          {
            enabled = true;
            name = "PDF";
          }
          {
            enabled = false;
            name = "BOOKMARKS";
          }
          {
            enabled = false;
            name = "CONTACT";
          }
          {
            enabled = false;
            name = "EVENT_TODO";
          }
          {
            enabled = false;
            name = "FONTS";
          }
          {
            enabled = false;
            name = "IMAGES";
          }
          {
            enabled = false;
            name = "MENU_DEFINITION";
          }
          {
            enabled = false;
            name = "MENU_EXPRESSION";
          }
          {
            enabled = false;
            name = "MENU_OTHER";
          }
          {
            enabled = false;
            name = "MENU_SPOTLIGHT_SUGGESTIONS";
          }
          {
            enabled = false;
            name = "MENU_WEBSEARCH";
          }
          {
            enabled = false;
            name = "MESSAGES";
          }
          {
            enabled = false;
            name = "MOVIES";
          }
          {
            enabled = false;
            name = "MUSIC";
          }
          {
            enabled = false;
            name = "PRESENTATIONS";
          }
          {
            enabled = false;
            name = "SOURCE";
          }
          {
            enabled = false;
            name = "SPREADSHEETS";
          }
        ];
      };
      "com.google.Chrome" = {
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;
        BackgroundModeEnabled = false;
        HighEfficiencyModeEnabled = true;
        MetricsReportingEnabled = false;
        PasswordManagerEnabled = false;
        PromotionalTabsEnabled = false;
      };
    };

    CustomSystemPreferences = {
      "/Library/Preferences/com.apple.SubmitDiagInfo" = {
        AutoSubmit = false;
      };
    };
  };
}
