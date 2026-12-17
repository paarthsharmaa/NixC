{moduleWithSystem, ...}: {
  flake.nixosModules.gpuScreenRecorder = moduleWithSystem (
    {self', ...}: {lib, ...}: {
      # The upstream module installs the KMS and global hotkey capabilities.
      programs.gpu-screen-recorder = {
        enable = true;
        package = lib.mkDefault self'.packages.gpu-screen-recorder;
        ui = {
          enable = true;
          package = lib.mkDefault self'.packages.gpu-screen-recorder-ui;
        };
      };
    }
  );

  perSystem = {pkgs, ...}: {
    packages = {
      inherit (pkgs) gpu-screen-recorder gpu-screen-recorder-ui;
    };
  };
}
