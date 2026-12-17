{self, ...}: {
  flake.nixosModules.media = {
    imports = with self.nixosModules; [
      mpv
      spotify
      loupe
      gpuScreenRecorder
      mixxx
      obsStudio
    ];
  };
}
