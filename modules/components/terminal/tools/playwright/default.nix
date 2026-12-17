{moduleWithSystem, ...}: {
  flake.nixosModules.playwright = moduleWithSystem (
    {self', ...}: {...}: {
      environment.systemPackages = [self'.packages.playwright];
    }
  );

  perSystem = {pkgs, ...}: {
    packages.playwright =
      pkgs.runCommand "playwright-cli-${pkgs.playwright.version}" {
        nativeBuildInputs = [pkgs.makeWrapper];
        meta = pkgs.playwright.meta // {mainProgram = "playwright-cli";};
      } ''
        makeWrapper ${pkgs.playwright}/cli.js "$out/bin/playwright-cli" \
          --add-flags cli \
          --set-default PLAYWRIGHT_BROWSERS_PATH ${pkgs.playwright.browsers-chromium} \
          --set-default PLAYWRIGHT_MCP_BROWSER chromium \
          --set-default PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD 1
      '';
  };
}
