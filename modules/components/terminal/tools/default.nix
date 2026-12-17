{self, ...}: {
  flake.nixosModules.tools = {...}: {
    imports = with self.nixosModules; [
      bat
      bluetui
      btop
      dix
      eza
      fastfetch
      fd
      fzf
      lazydocker
      lazygit
      playwright
      rom
      rg
      wlctl
      yazi
      zoxide
    ];
  };
}
