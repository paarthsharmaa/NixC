{inputs, moduleWithSystem, ...}: {
  flake.nixosModules.codex = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.codex];

      environment.etc."codex/config.toml".text = ''
        sandbox_mode = "workspace-write"
        web_search = "live"

        [sandbox_workspace_write]
        network_access = true
      '';
    }
  );

  perSystem = {pkgs, inputs', self', ...}: {
    packages.codex = inputs.wrappers.lib.wrapPackage(
      {...}: {
        inherit pkgs;
        package = inputs'.llm-agents.packages.codex;
        runtimePkgs = [self'.packages.git];
      }
    );
  };
}
