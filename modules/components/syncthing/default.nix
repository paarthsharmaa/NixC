{moduleWithSystem, ...}: {
  flake.nixosModules.syncthingPackage = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.syncthing];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.syncthing = pkgs.syncthing;
  };
}
