{moduleWithSystem, ...}: {
  flake.nixosModules.uptimeKumaPackage = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.uptime-kuma];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.uptime-kuma = pkgs.uptime-kuma;
  };
}
