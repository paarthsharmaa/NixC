{
  moduleWithSystem,
  self,
  ...
}: {
  flake.nixosModules.ardour = moduleWithSystem (
    {
      pkgs,
      self',
      ...
    }: {...}: {
      imports = [self.nixosModules.matugen];
      environment.systemPackages = [self'.packages.ardour];

      nixc.matugen = {
        templates."ardour-matugen.colors" = self'.packages.ardour-matugen-template;
        publishers.ardour = pkgs.replaceVars ./config/publish-theme.sh {
          version = pkgs.lib.versions.major self'.packages.ardour.version;
        };
      };
    }
  );

  perSystem = {pkgs, ...}: {
    packages.ardour = pkgs.ardour.overrideAttrs (previous: {
      patches = (previous.patches or []) ++ [./session-superclock.patch];
    });

    packages.ardour-matugen-template = pkgs.runCommand "ardour-matugen.colors" {
      stockThemes = "${pkgs.ardour}/share/ardour${pkgs.lib.versions.major pkgs.ardour.version}/themes";
      palette = ./matugen.sed;
    } (builtins.readFile ./compose-theme.sh);
  };
}
