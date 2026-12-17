{self, ...}: {
  flake.nixosModules.editors = {
    imports = with self.nixosModules; [
      nvim
      vscodium
      ardour
      audacity
      blender
      gimp
      kdenlive
    ];
  };
}
