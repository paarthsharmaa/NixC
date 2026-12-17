{moduleWithSystem, ...}: {
  flake.nixosModules.resticPackage = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.restic];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.restic = pkgs.restic;
  };
}
