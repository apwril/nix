{
  deadnix,
  lib,
  nixfmt,
  statix,
  treefmt,
  writeShellScriptBin,
}:
treefmt.withConfig {
  runtimeInputs = [
    deadnix
    nixfmt
    statix
    (writeShellScriptBin "statix-fix" ''
      for file in "$@"; do
        ${lib.meta.getExe statix} fix "$file"
      done
    '')
  ];

  settings = {
    on-unmatched = "info";
    tree-root-file = "flake.nix";

    excludes = [ "secrets/*" ];

    formatter = {
      deadnix = {
        command = "deadnix";
        options = [ "--edit" ];
        includes = [ "*.nix" ];
      };

      nixfmt = {
        command = "nixfmt";
        includes = [ "*.nix" ];
      };

      statix = {
        command = "statix-fix";
        includes = [ "*.nix" ];
      };
    };
  };
}
