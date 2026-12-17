{
  moduleWithSystem,
  self,
  ...
}: {
  flake.nixosModules.blender = moduleWithSystem (
    {
      pkgs,
      self',
      ...
    }: {...}: {
      imports = [self.nixosModules.matugen];
      environment.systemPackages = [self'.packages.blender];

      nixc.matugen = {
        templates."blender-matugen.xml" = self'.packages.blender-matugen-template;
        publishers.blender = pkgs.replaceVars ./config/publish-theme.sh {
          version = pkgs.lib.versions.majorMinor self'.packages.blender.version;
        };
      };
    }
  );

  perSystem = {pkgs, ...}: {
    packages.blender = pkgs.blender;

    packages.blender-matugen-template = pkgs.runCommand "blender-matugen.xml" {
      stockThemes = "${pkgs.blender}/share/blender/${pkgs.lib.versions.majorMinor pkgs.blender.version}/scripts/presets/interface_theme";
      darkPalette = ./dark.xml;
      lightPalette = ./light.sed;
    } (builtins.readFile ./compose-theme.sh);
  };
}
