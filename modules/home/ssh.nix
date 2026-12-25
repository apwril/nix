{
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in
{
  home.file = {
    ".ssh/main.pub".text = ''
      ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINVLzKXoBVMvVQmWws3zTcROULwauF7cj+hYzEG0RJZM April's Private Key
    '';

    ".ssh/allowed_signers".text = ''
      aivy@openjdk.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGTuLMD7UqkVUoItkglf7gIPQbaGh1ZIfQx2NrAlHsiu
      aivy@openjdk.org,ivyapril2005@gmail.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINVLzKXoBVMvVQmWws3zTcROULwauF7cj+hYzEG0RJZM
    '';
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "codeberg.org github.com" = {
        User = "git";
        IdentityFile = "~/.ssh/main.pub";
        IdentitiesOnly = true;
      };

      gcp.HostName = "35.214.3.20";
      gcp-wg.HostName = "10.100.0.1";
      thistle.HostName = "192.168.1.49";
      thistle-wg.HostName = "10.100.0.3";
      nettle.HostName = "192.168.1.45";
      nettle-wg.HostName = "10.100.0.4";
      moss.HostName = "moss.local";
      moss-wg.HostName = "10.100.0.5";
      fern = {
        HostName = "fern.local";
        HostKeyAlias = "fern";
      };
      fern-win = {
        HostName = "fern-win.local";
        HostKeyAlias = "fern-win";
      };

      "gcp gcp-wg thistle thistle-wg nettle nettle-wg moss moss-wg fern fern-win" = {
        User = "april";
        IdentityFile = "~/.ssh/main.pub";
        IdentitiesOnly = true;
      };

      "*" = {
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
      }
      // (
        if isDarwin then
          {
            IdentityAgent = "\"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock\"";
          }
        else
          { }
      );
    };
  };
}
