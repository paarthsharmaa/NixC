{
  inputs,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.rom = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.rom];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.rom = inputs.wrappers.lib.wrapPackage (
      {...}: {
        package = pkgs.rom;
        inherit pkgs;
      }
    );
  };
}
