{inputs, ...}: {
  flake.nixosModules.secrets = {
    lib,
    pkgs,
    ...
  }: {
    imports = [inputs.sops-nix.nixosModules.sops];

    environment.systemPackages = [pkgs.age pkgs.sops];
    sops.age.keyFile = lib.mkDefault "/var/lib/sops-nix/key.txt";
  };
}
