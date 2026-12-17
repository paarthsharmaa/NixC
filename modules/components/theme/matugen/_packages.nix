{
  inputs,
  pkgs,
  hyprland,
  tmux,
  templates ? {},
  publishers ? {},
}: rec {
  matugen = inputs.wrappers.lib.wrapPackage {
    inherit pkgs;
    package = pkgs.matugen;
    flags."--config" = "${import ./config/_matugen.nix {inherit pkgs templates;}}";
  };

  theme-apply = pkgs.writeShellApplication {
    name = "theme-apply";

    runtimeInputs = [
      matugen
      hyprland
      tmux
      pkgs.coreutils
      pkgs.diffutils
      pkgs.gnugrep
      pkgs.gnused
      pkgs.util-linux
      pkgs.glib
      pkgs.librsvg
      pkgs.neovim-unwrapped
      pkgs.swaynotificationcenter
    ];

    # on_surface comes from the rendered Matugen palette.
    excludeShellChecks = ["SC2154"];

    text =
      ''
        export XDG_DATA_DIRS="${pkgs.glib.getSchemaDataDirPath pkgs.gsettings-desktop-schemas}:''${XDG_DATA_DIRS:-}"
        wlogout_assets=${pkgs.wlogout}/share/wlogout/assets
        kitten=${pkgs.lib.getExe' pkgs.kitty "kitten"}
        theme_publishers=(${pkgs.lib.escapeShellArgs (map (publisher: "${publisher}") (builtins.attrValues publishers))})
      ''
      + builtins.readFile ./config/theme-apply.sh;
  };
}
