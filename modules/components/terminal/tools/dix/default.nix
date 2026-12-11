{ 
  inputs,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.dix= moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.dix];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.dix= inputs.wrappers.lib.wrapPackage (
      {...}: {
        inherit pkgs;
        package = pkgs.dix;
      }
    );
  };
}
