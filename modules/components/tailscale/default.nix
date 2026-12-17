{moduleWithSystem, ...}: {
  flake.nixosModules.tailscalePackage = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.tailscale];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.tailscale = pkgs.tailscale;
  };
}
