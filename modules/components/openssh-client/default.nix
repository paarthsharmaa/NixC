{moduleWithSystem, ...}: {
  flake.nixosModules.opensshClient = moduleWithSystem (
    {self', ...}: {lib, ...}: {
      programs.ssh.package = lib.mkDefault self'.packages.openssh;
    }
  );

  perSystem = {pkgs, ...}: {
    packages.openssh = pkgs.openssh;
  };
}
