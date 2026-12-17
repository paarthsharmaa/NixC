{moduleWithSystem, ...}: {
  flake.nixosModules.headscalePackage = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.headscale];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.headscale = pkgs.headscale;
  };
}
