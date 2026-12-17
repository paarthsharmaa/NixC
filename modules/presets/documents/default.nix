{self, ...}: {
  flake.nixosModules.documents = {
    imports = with self.nixosModules; [
      zathura
      libreoffice
      obsidian
    ];
  };
}
