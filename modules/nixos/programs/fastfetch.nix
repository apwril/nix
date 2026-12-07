{
  pkgs,
  ...
}:
let
  jsonFormat = pkgs.formats.json { };
in
{
  environment = {
    systemPackages = [ pkgs.fastfetch ];

    etc."fastfetch/config.jsonc".source = jsonFormat.generate "fastfetch-config.jsonc" {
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
  };
}
