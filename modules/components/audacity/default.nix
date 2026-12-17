{moduleWithSystem, ...}: {
  flake.nixosModules.audacity = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.audacity];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.audacity = pkgs.audacity;
  };
}
