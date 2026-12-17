{moduleWithSystem, ...}: {
  flake.nixosModules.adguardhomePackage = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.adguardhome];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.adguardhome = pkgs.adguardhome;
  };
}
