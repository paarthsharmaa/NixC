{self, ...}: {
  flake.nixosModules.terminal = {
    imports = with self.nixosModules; [
      aria2
      devenv
      git
      gitlogue
      gittype
      jj
      kitty
      tmux
      tools
      wiremix
      zsh
    ];
  };
}
