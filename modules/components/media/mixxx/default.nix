{
  moduleWithSystem,
  self,
  ...
}: {
  flake.nixosModules.mixxx = moduleWithSystem (
    {
      pkgs,
      self',
      ...
    }: {...}: {
      imports = [self.nixosModules.matugen];
      environment.systemPackages = [self'.packages.mixxx];

      nixc.matugen = {
        templates."mixxx-matugen.qss" = self'.packages.mixxx-matugen-template;
        publishers.mixxx = pkgs.replaceVars ./config/publish-theme.sh {
          manifest = self'.packages.mixxx-matugen-manifest;
        };
      };
    }
  );

  perSystem = {pkgs, ...}: {
    packages.mixxx = pkgs.mixxx;

    packages.mixxx-matugen-manifest =
      pkgs.runCommand "mixxx-matugen-skin.xml" {
        stockManifest = "${pkgs.mixxx}/share/mixxx/skins/Deere/skin.xml";
      } ''
        sed -f ${./config/skin.sed} "$stockManifest" > "$out"
      '';

    packages.mixxx-matugen-template = pkgs.runCommand "mixxx-matugen.qss" {
      stockStyle = "${pkgs.mixxx}/share/mixxx/skins/Deere/style.qss";
      palette = ./matugen.qss;
    } (builtins.readFile ./compose-theme.sh);
  };
}
