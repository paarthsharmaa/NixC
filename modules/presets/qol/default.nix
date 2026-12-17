{self, ...}: {
  flake.nixosModules.qol = {
    imports = with self.nixosModules; [
      theme
      desktopApps
      browsers
      defaultApps
      documents

      mpv
      spotify
      loupe
    ];
  };
}
