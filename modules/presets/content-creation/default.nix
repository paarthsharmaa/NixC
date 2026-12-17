{self, ...}: {
  flake.nixosModules.contentCreation = {
    imports = with self.nixosModules; [
      obsStudio
      gpuScreenRecorder
      kdenlive
      gimp
      ardour
      mixxx
      audacity
      blender
    ];
  };
}
