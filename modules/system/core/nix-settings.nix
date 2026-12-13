{inputs, ...}: {
  flake.nixosModules.nix = {...}: {
    nix = {
      settings = {
        cores = 0;

        extra-substituters = ["https://cache.numtide.com"];
        extra-trusted-public-keys = [
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];

        trusted-users = [
          "root"
        ];
        
        allowed-users = [
          "root"
          "paarth"
        ];

        download-buffer-size = 500 * 1024 * 1024;

        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };

      registry.nixpkgs.flake = inputs.nixpkgs;

      nixPath = [
        "nixpkgs=${inputs.nixpkgs}"
      ];

      optimise.automatic = true;

      gc = {
        automatic = true;
        dates = "daily";
        options = "--delete-older-than 30d";
      };
    };

    nixpkgs.config.allowUnfree = true;
  };
}
