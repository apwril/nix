{
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  settingsDir =
    if isDarwin then "$HOME/Library/Application Support/Code/User" else "$HOME/.config/Code/User";
  seedSettings = (pkgs.formats.json { }).generate "vscode-seed-settings.json" {
    "editor.fontFamily" = "'BerkeleyMono Nerd Font', 'Berkeley Mono', monospace";
    "editor.fontLigatures" = true;
    "terminal.integrated.fontFamily" = "'BerkeleyMono Nerd Font'";
    "telemetry.telemetryLevel" = "off";
    "workbench.colorTheme" = "Catppuccin Mocha";
  };
in
{
  # seed writable vscode settings once so ui tweaks keep working
  home.activation.seedVscodeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${settingsDir}"
    if [ ! -e "${settingsDir}/settings.json" ]; then
      install -m 644 "${seedSettings}" "${settingsDir}/settings.json"
    fi
  '';
}
