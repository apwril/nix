let
  release = "/nix/var/nix/profiles/aprl";
  listen = [
    {
      addr = "10.100.0.4";
      port = 3100;
    }
  ];
  private = ''
    allow 10.100.0.1;
    deny all;
    access_log off;
  '';
  api = {
    proxyPass = "http://127.0.0.1:3001";
    extraConfig = ''
      proxy_set_header Host $host;
      proxy_http_version 1.1;
      proxy_set_header Connection "";
      proxy_buffering off;
      proxy_request_buffering off;
      proxy_read_timeout 1800s;
      proxy_send_timeout 1800s;
    '';
  };
in
{
  systemd.services.aprl = {
    description = "aprl.pet dashboard and downloads";
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = "${release}/bin/aprl";
    environment = {
      APRL_DB = "/var/lib/aprl/aprl.sqlite";
      NETTLE_FILES_DIR = "/var/lib/aprl/files";
      SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      APRL_SERVICES = builtins.toJSON [
        {
          name = "aprl.pet";
          url = "https://aprl.pet/";
          check = "https://aprl.pet/";
        }
        {
          name = "dashboard";
          url = "https://dash.aprl.pet/";
          check = "https://dash.aprl.pet/api/health";
        }
        {
          name = "rtings";
          url = "https://rtings.aprl.pet/";
          check = "https://rtings.aprl.pet/api/rtings";
        }
        {
          name = "files";
          url = "https://files.aprl.pet/";
        }
      ];
    };
    serviceConfig = {
      ExecStart = "${release}/bin/aprl";
      LoadCredentialEncrypted = [
        "aprl.DISCORD_CLIENT_ID"
        "aprl.DISCORD_CLIENT_SECRET"
        "aprl.DISCORD_OWNER_ID"
        "aprl.SPOTIFY_CLIENT_ID"
        "aprl.SPOTIFY_CLIENT_SECRET"
        "aprl.R2_ACCOUNT_ID"
        "aprl.R2_BUCKET"
        "aprl.R2_API_TOKEN"
      ];
      Restart = "on-failure";
      RestartSec = 5;
      DynamicUser = true;
      StateDirectory = "aprl";
      StateDirectoryMode = "0700";
      UMask = "0077";
      NoNewPrivileges = true;
      PrivateTmp = true;
      PrivateDevices = true;
      ProtectHome = true;
      ProtectSystem = "strict";
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      RestrictNamespaces = true;
      RestrictSUIDSGID = true;
      CapabilityBoundingSet = "";
    };
  };

  services.nginx.virtualHosts = {
    "aprl.pet" = {
      inherit listen;
      root = "${release}/share/home";
      extraConfig = private + ''
        absolute_redirect off;
        add_header Referrer-Policy no-referrer always;
        rewrite ^/about/?$ / permanent;
        rewrite ^/(?:blogs?|posts|articles?)(?:/(.*))?$ /writing/$1 permanent;
      '';
      locations = {
        "/api/" = api;
        "/".extraConfig = ''
          error_page 404 /404.html;
        '';
        "= /_redirects".return = "404";
        "/_app/immutable/".extraConfig = ''
          add_header Cache-Control "public, max-age=31536000, immutable";
        '';
      };
    };
    "rtings.aprl.pet".locations."= /api/analytics" = api;
    "dash.aprl.pet" = {
      inherit listen;
      root = "${release}/share/dash";
      extraConfig = private + ''
        client_max_body_size 300000000;
        client_body_timeout 1800s;
        add_header X-Frame-Options DENY always;
        add_header Referrer-Policy no-referrer always;
      '';
      locations = {
        "/api/" = api;
        "= /".tryFiles = "/index.html =404";
        "/assets/".extraConfig = ''
          expires 1y;
        '';
      };
    };
    "dl.aprl.pet" = {
      inherit listen;
      extraConfig = private;
      locations."/" = api;
    };
  };
}
