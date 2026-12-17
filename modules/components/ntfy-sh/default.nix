{moduleWithSystem, ...}: {
  flake.nixosModules.ntfyPackage = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.ntfy-sh];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.ntfy-sh = pkgs.ntfy-sh;
  };
}
