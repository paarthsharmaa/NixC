{self, ...}: {
  flake.nixosModules.serverTools = {
    imports = with self.nixosModules; [
      adguardhomePackage
      forgejoPackage
      headscalePackage
      ntfyPackage
      opensshClient
      resticPackage
      syncthingPackage
      tailscalePackage
      uptimeKumaPackage
    ];
  };
}
