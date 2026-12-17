{self, ...}: {
  flake.nixosModules.tailscale = {
    imports = [self.nixosModules.tailscalePackage];

    services.tailscale = {
      enable = true;

      openFirewall = true;
      useRoutingFeatures = "server";

      # Applied independently of authKeyFile, including after manual login.
      extraSetFlags = [
        "--ssh"
        "--accept-dns=false"
      ];
    };
  };
}
