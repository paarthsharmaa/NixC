{moduleWithSystem, ...}: {
  flake.nixosModules.forgejoPackage = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.forgejo];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.forgejo = pkgs.forgejo;
  };
}
