{
  pkgs,
  ...
}:
let
  sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINVLzKXoBVMvVQmWws3zTcROULwauF7cj+hYzEG0RJZM April's Private Key";

  wallpaper = pkgs.fetchurl {
    url = "https://files.aprl.pet/Wallpapers/62.jpg";
    hash = "sha256-2ajg79xGU6lYjmvE3qh6w1RgrnpHPSOSK5QxeYX7TGg=";
  };
in
{
  programs.zsh.enable = true;

  # key only remote login so moss is always reachable over lan (moss.local) or wireguard
  services.openssh = {
    enable = true;
    extraConfig = ''
      KbdInteractiveAuthentication no
      PasswordAuthentication no
      PermitRootLogin no
    '';
  };

  # raise open file descriptor limits for openjdk and large builds
  launchd.daemons = {
    maxfiles.serviceConfig = {
      Label = "org.nixos.maxfiles";
      ProgramArguments = [
        "/bin/launchctl"
        "limit"
        "maxfiles"
        "65536"
        "524288"
      ];
      RunAtLoad = true;
    };

    # raise socket backlog and tcp auto tuning buffer ceilings
    sysctl.serviceConfig = {
      Label = "org.nixos.sysctl";
      ProgramArguments = [
        "/bin/sh"
        "-c"
        ''
          for kv in \
            kern.maxfiles=524288 \
            kern.maxfilesperproc=262144 \
            kern.ipc.somaxconn=4096 \
            kern.ipc.maxsockbuf=8388608 \
            net.inet.tcp.autorcvbufmax=8388608 \
            net.inet.tcp.autosndbufmax=8388608
          do
            /usr/sbin/sysctl -w "$kv" >/dev/null 2>&1 || true
          done
        ''
      ];
      RunAtLoad = true;
    };
  };

  system.activationScripts.postActivation.text = ''
    uid="$(/usr/bin/id -u april)"

    # keep april's main ssh key authorised with strict permissions
    install -d -m 700 -o april -g staff /Users/april/.ssh
    if [ ! -f /Users/april/.ssh/authorized_keys ]; then
      install -m 600 -o april -g staff /dev/null /Users/april/.ssh/authorized_keys
    fi
    if ! /usr/bin/grep -qF "${sshPublicKey}" /Users/april/.ssh/authorized_keys; then
      printf '%s\n' "${sshPublicKey}" >> /Users/april/.ssh/authorized_keys
    fi
    chown april:staff /Users/april/.ssh/authorized_keys
    chmod 600 /Users/april/.ssh/authorized_keys

    # enable developer tools access so lldb and profilers do not prompt for a password
    /usr/sbin/DevToolsSecurity -enable >/dev/null 2>&1 || true
    /usr/sbin/dseditgroup -o edit -a april -t user _developer >/dev/null 2>&1 || true

    # strip quarantine flags from brew-nix apps so they open without gatekeeper prompts
    /usr/bin/xattr -dr com.apple.quarantine "/Applications/Nix Apps" >/dev/null 2>&1 || true

    # ensure user config directories stay owned by april
    for dir in \
      /Users/april/.config \
      /Users/april/.local \
      /Users/april/.local/share \
      /Users/april/Pictures/Wallpapers
    do
      install -d -o april -g staff "$dir"
    done

    # copy wallpaper outside the nix store so macos keeps it across gc and apply it
    install -m 644 -o april -g staff "${wallpaper}" /Users/april/Pictures/Wallpapers/62.jpg
    /bin/launchctl asuser "$uid" /usr/bin/sudo -u april \
      "${pkgs.desktoppr}/bin/desktoppr" /Users/april/Pictures/Wallpapers/62.jpg >/dev/null 2>&1 || true

    # set google chrome as default browser if not already set
    current_browser="$(/bin/launchctl asuser "$uid" /usr/bin/sudo -u april "${pkgs.defaultbrowser}/bin/defaultbrowser" 2>/dev/null | /usr/bin/awk '/^\*/ {print $2}' || true)"
    if [ "$current_browser" != "chrome" ]; then
      /bin/launchctl asuser "$uid" /usr/bin/sudo -u april \
        "${pkgs.defaultbrowser}/bin/defaultbrowser" chrome >/dev/null 2>&1 || true
    fi

    # keep spotlight out of the nix store volume
    /usr/bin/mdutil -i off /nix >/dev/null 2>&1 || true

    # keep spotlight out of build heavy project and cache trees
    for dir in \
      /Users/april/Documents/Projects \
      /Users/april/.cache \
      /Users/april/.cargo \
      /Users/april/.ccache \
      /Users/april/.gradle \
      /Users/april/.m2 \
      /Users/april/.npm \
      /Users/april/.local/share/nix
    do
      mkdir -p "$dir"
      chown april:staff "$dir"
      touch "$dir/.metadata_never_index"
      chown april:staff "$dir/.metadata_never_index"
    done

    # disable background wake clutter and avoid sleep during active ac builds
    /usr/bin/pmset -a powernap 0 proximitywake 0 >/dev/null 2>&1 || true
    /usr/bin/pmset -c ttyskeepawake 1 disksleep 0 >/dev/null 2>&1 || true

    # restart finder so desktop hiding and window defaults apply right away
    /usr/bin/killall Finder >/dev/null 2>&1 || true
  '';
}
