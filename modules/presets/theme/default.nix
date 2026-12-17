{self, ...}: {
  flake.nixosModules.theme = {
    imports = with self.nixosModules; [
      matugen
      qtTheme
    ];
  };
}
