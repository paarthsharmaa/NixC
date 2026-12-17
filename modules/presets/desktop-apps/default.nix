{self, ...}: {
  flake.nixosModules.desktopApps = {
    imports = with self.nixosModules; [
      dolphin
      fuzzel
      cheese
      persepolis
    ];
  };
}
