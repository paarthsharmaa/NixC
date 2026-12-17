{
  pkgs,
  templates,
}:
(pkgs.formats.toml {}).generate "matugen.toml" {
  # Additional terminal colors harmonized with the wallpaper.
  config.custom_colors = {
    red = "#e5534b";
    green = "#57ab5a";
    yellow = "#c69026";
    blue = "#539bf5";
    magenta = "#b083f0";
    cyan = "#39c5cf";
  };

  templates =
    builtins.mapAttrs (_: {
      input,
      output,
    }: {
      input_path = input;
      output_path = "~/.cache/matugen/${output}";
    }) {
      quickshell = {
        input = ../templates/quickshell.json;
        output = "quickshell.json";
      };
      swaync = {
        input = pkgs.runCommand "matugen-swaync.css" {} ''
          cat ${pkgs.swaynotificationcenter}/etc/xdg/swaync/style.css \
            ${../templates/swaync-colors.css} > "$out"
        '';
        output = "swaync.css";
      };
      gtk = {
        input = ../templates/gtk.css;
        output = "gtk.css";
      };
      kdeglobals = {
        input = ../templates/kdeglobals;
        output = "kdeglobals";
      };
      qt = {
        input = ../templates/qt-colors.conf;
        output = "qt-colors.conf";
      };
      hyprland = {
        input = ../templates/hyprland-colors.lua;
        output = "hyprland-colors.lua";
      };
      hyprlock = {
        input = ../templates/hyprlock.conf;
        output = "hyprlock.conf";
      };
      wlogout = {
        input = ../templates/wlogout.css;
        output = "wlogout.css";
      };
      kitty = {
        input = ../templates/kitty-colors.conf;
        output = "kitty-colors.conf";
      };
      nvim = {
        input = ../templates/nvim-colors.lua;
        output = "nvim-colors.lua";
      };
      tmux = {
        input = ../templates/tmux-colors.conf;
        output = "tmux-colors.conf";
      };
      sddm = {
        input = ../templates/sddm-theme.conf;
        output = "sddm-theme.conf";
      };
      shell = {
        input = ../templates/colors.sh;
        output = "colors.sh";
      };
    }
    // builtins.mapAttrs (name: input: {
      input_path = input;
      output_path = "~/.cache/matugen/${name}";
    })
    templates;
}
