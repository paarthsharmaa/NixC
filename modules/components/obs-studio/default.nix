{
  moduleWithSystem,
  self,
  ...
}: {
  flake.nixosModules.obsStudio = moduleWithSystem (
    {self', ...}: {...}: {
      imports = [self.nixosModules.matugen];
      environment.systemPackages = [self'.packages.obs-studio];

      nixc.matugen = {
        templates."obs-matugen.ovt" = self'.packages.obs-matugen-template;
        publishers.obsStudio = ./config/publish-theme.sh;
      };
    }
  );

  perSystem = {pkgs, ...}: {
    packages.obs-studio = pkgs.obs-studio;

    packages.obs-matugen-template =
      pkgs.runCommand "obs-matugen.ovt" {
        stockVariant = "${pkgs.obs-studio}/share/obs/obs-studio/themes/Yami_Light.ovt";
        palette = ./matugen.ovt;
      } ''
        awk -f ${./compose-theme.awk} "$stockVariant" "$palette" > "$out"
      '';
  };
}
