{moduleWithSystem, ...}: {
  flake.nixosModules.gimp = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.gimp];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.gimp = pkgs.gimp;
  };
}
