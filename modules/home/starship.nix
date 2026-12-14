{
  lib,
  ...
}:
let
  inherit (lib.strings) concatStrings;

  fmt = symbol: {
    inherit symbol;
    format = "[$symbol ]($style)";
  };
in
{
  catppuccin.starship.enable = false;

  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      add_newline = true;
      command_timeout = 500;
      format = concatStrings [
        "[╭╴](bright-black)"
        "$all[╰─](bright-black) "
      ];

      character.disabled = true;
      battery.disabled = true;

      container = fmt "";
      python = fmt "";
      nodejs = fmt "";
      lua = fmt "";
      rust = fmt "";
      java = fmt "";
      c = fmt "";
      zig = fmt "";
      golang = fmt "";
      docker_context = fmt "";
      nix_shell = fmt "";

      username = {
        style_user = "white";
        style_root = "red";
        format = "[$user]($style) ";
        show_always = true;
      };

      hostname.format = "[$ssh_symbol$hostname]($style) ";

      directory = {
        truncation_length = 3;
        truncation_symbol = "…/";
        home_symbol = "";
        read_only_style = "red";
        read_only = " 󰌾";
        format = "at [$path]($style)[$read_only]($read_only_style) ";

        substitutions = {
          "/Documents" = "󰈙";
          "/documents" = "󰈙";
          "/Downloads" = "";
          "/downloads" = "";
          "/media/music" = "";
          "/media/pictures" = "";
          "/media/videos" = "";
          "/Music" = "";
          "/Pictures" = "";
          "/Videos" = "";
          "/dev" = "";
          "/.config" = "";
        };
      };

      git_branch = {
        symbol = " ";
        format = "on [$symbol$branch]($style) ";
        truncation_length = 4;
        truncation_symbol = "…/";
        style = "green";
      };

      git_status = {
        format = "[\\($all_status$ahead_behind\\)]($style) ";
        style = "green";
        conflicted = "🏳";
        up_to_date = "󰄬";
        untracked = "󰋗";
        ahead = "⇡\${count}";
        diverged = "⇕⇡\${ahead_count}⇣\${behind_count}";
        behind = "⇣\${count}";
        stashed = "󰏗";
        modified = "󰏫";
        staged = "[++\\($count\\)](green)";
        renamed = "󰁕";
        deleted = "󰆴";
      };
    };
  };
}
