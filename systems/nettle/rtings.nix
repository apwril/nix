{ pkgs, ... }:
let
  release = "/nix/var/nix/profiles/rtings";
  database = "/var/lib/rtings/rtings.sqlite";
  cache = "/var/cache/rtings";
  backend = {
    proxyPass = "http://127.0.0.1:3000";
    extraConfig = ''
      proxy_set_header Host $host;
      proxy_http_version 1.1;
      proxy_set_header Connection "";
      proxy_buffering off;
      limit_req zone=rtings burst=100 nodelay;
      limit_req_status 429;
    '';
  };
  sandbox = {
    User = "rtings";
    Group = "rtings";
    CacheDirectory = "rtings";
    CacheDirectoryMode = "0700";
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
in
{
  users = {
    groups.rtings = { };
    users.rtings = {
      group = "rtings";
      isSystemUser = true;
    };
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/rtings 0750 root rtings -"
    "z ${database} 0440 root rtings -"
  ];

  systemd.services = {
    rtings = {
      description = "RTINGS catalogue and MCP server";
      wantedBy = [ "multi-user.target" ];
      environment = {
        RTINGS_DB = database;
        RTINGS_IMAGE_CACHE = cache;
        SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      };
      serviceConfig = sandbox // {
        ExecStart = "${release}/bin/site";
        Restart = "on-failure";
        RestartSec = 5;
        MemoryMax = "1536M";
      };
    };

    rtings-trim = {
      description = "Keep the most recently used 32 GiB of RTINGS photos";
      startAt = "*:0/15";
      path = [
        pkgs.findutils
        pkgs.gawk
      ];
      serviceConfig = sandbox // {
        Type = "oneshot";
        WorkingDirectory = cache;
        Nice = 15;
        IOSchedulingClass = "idle";
        PrivateNetwork = true;
      };
      script = ''
        set -o pipefail
        # count allocated 512 byte blocks, skipping downloads still in progress
        find . -regextype posix-extended -type f -regex './[0-9a-f]{2}/[0-9a-f]{64}' -printf '%A@ %b %p\n' |
          sort -nr | awk '{ blocks += $2 } blocks > 32 * 1024 * 1024 * 2 { print $3 }' |
          xargs -r rm -f --
      '';
    };

    nginx = {
      after = [ "wireguard-wg0.service" ];
      wants = [ "wireguard-wg0.service" ];
    };
  };

  services.nginx = {
    enable = true;
    recommendedGzipSettings = true;
    appendHttpConfig = ''
      limit_req_zone $http_x_forwarded_for zone=rtings:2m rate=30r/s;
    '';
    virtualHosts."rtings.aprl.pet" = {
      listen = [
        {
          addr = "10.100.0.4";
          port = 3100;
        }
      ];
      root = "${release}/share/rtings";
      extraConfig = ''
        allow 10.100.0.1;
        deny all;
        access_log off;
        client_max_body_size 64k;
      '';
      locations = {
        "= /api/rtings" = backend;
        "/api/rtings/" = backend;
        "= /mcp" = backend;
        "= /".tryFiles = "/index.html =404";
        "/" = {
          tryFiles = "$uri.html $uri =404";
          extraConfig = ''
            error_page 404 /404.html;
          '';
        };
        "/_app/immutable/".extraConfig = ''
          add_header Cache-Control "public, max-age=31536000, immutable";
        '';
      };
    };
  };
}
