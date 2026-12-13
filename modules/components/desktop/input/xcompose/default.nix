{self, ...}: {
  flake.nixosModules.xcompose = {
    config,
    lib,
    ...
  }: let
    cfg = config.nixc.xcompose;
    hasPrivateEntries = cfg.encryptedFile != null;
  in {
    imports = [self.nixosModules.secrets];

    options.nixc.xcompose.encryptedFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "SOPS binary-format file containing private XCompose entries.";
    };

    config = {
      environment.sessionVariables.XCOMPOSEFILE = "/etc/xdg/nixc/XCompose";
      environment.etc."xdg/nixc/XCompose".text =
        builtins.readFile ./XCompose
        + lib.optionalString hasPrivateEntries ''

          include "${config.sops.secrets.xcompose.path}"
        '';

      sops.secrets.xcompose = lib.mkIf hasPrivateEntries {
        sopsFile = cfg.encryptedFile;
        format = "binary";
        owner = "paarth";
        mode = "0400";
      };
    };
  };
}
