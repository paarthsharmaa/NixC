{moduleWithSystem, ...}: {
  flake.nixosModules.kdenlive = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.kdenlive];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.kdenlive = pkgs.kdePackages.kdenlive;
  };
}
