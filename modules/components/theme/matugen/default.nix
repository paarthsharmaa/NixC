# Standalone Matugen packages share the desktop defaults. The NixOS module
# adds templates and publication scripts from the apps enabled on the host.
{
  inputs,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.matugen = moduleWithSystem (
    {
      pkgs,
      self',
      ...
    }: {
      config,
      lib,
      matugenPackages,
      ...
    }: {
      key = toString ./default.nix;

      options.nixc.matugen = {
        templates = lib.mkOption {
          type = lib.types.attrsOf lib.types.path;
          default = {};
          description = "Extra Matugen templates indexed by output filename.";
        };

        publishers = lib.mkOption {
          type = lib.types.attrsOf lib.types.path;
          default = {};
          description = "Shell files sourced by theme-apply to publish rendered app themes.";
        };

        themeApply = lib.mkOption {
          type = lib.types.package;
          readOnly = true;
          default = matugenPackages.theme-apply;
          description = "The theme-apply command with this system's Matugen templates.";
        };
      };

      options.nixc.hyprlock.fingerprint = lib.mkEnableOption "Hyprlock's native fingerprint authentication";

      config = {
        _module.args.matugenPackages = import ./_packages.nix {
          inherit inputs pkgs;
          inherit (self'.packages) hyprland tmux;
          inherit (config.nixc.matugen) templates publishers;
        };

        environment.systemPackages = [
          matugenPackages.matugen
          config.nixc.matugen.themeApply
        ];

        environment.etc."xdg/hypr/hyprlock-auth.conf".source = pkgs.replaceVars ./config/hyprlock-auth.conf {
          fingerprint = lib.boolToString config.nixc.hyprlock.fingerprint;
          fingerprintPrompt = lib.optionalString config.nixc.hyprlock.fingerprint (
            builtins.readFile ./config/hyprlock-fingerprint.conf
          );
        };

        programs.dconf.enable = true;

        systemd.user.services.theme-restore = {
          description = "Re-apply the last matugen theme after login";
          wantedBy = ["graphical-session.target"];
          partOf = ["graphical-session.target"];
          after = ["graphical-session.target"];

          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${lib.getExe config.nixc.matugen.themeApply} --restore";
          };
        };
      };
    }
  );

  perSystem = {
    pkgs,
    self',
    ...
  }: {
    packages = import ./_packages.nix {
      inherit inputs pkgs;
      inherit (self'.packages) hyprland tmux;
    };
  };
}
