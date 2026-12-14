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
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
      logo = {
        type = "small";
        padding = {
          top = 1;
          left = 2;
          right = 3;
        };
      };
      modules = [
        "break"
        "title"
        "separator"
        "os"
        "cpu"
        "gpu"
        "display"
        "memory"
        "disk"
        "break"
      ];
    };
  };
}
