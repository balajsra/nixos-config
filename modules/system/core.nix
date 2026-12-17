{ self, ... }:

{
  flake.nixosModules.core =
    {
      config,
      inputs,
      ...
    }:
    {
      # Unfree Software: https://wiki.nixos.org/wiki/Unfree_Software
      nixpkgs.config.allowUnfree = true;

      # List of insecure overrides
      nixpkgs.config.permittedInsecurePackages = [
        "electron-41.10.7"
      ];

      # List of overlays
      nixpkgs.overlays = [
        inputs.dracula-signal-desktop-theme.overlays
        inputs.mango.overlays.default
        self.overlays.default
      ];

      # Run unpatched dynamic binaries on NixOS
      programs.nix-ld.enable = true;

      sops = {
        secrets."ACCESS_TOKENS_STRING" = {
          mode = "0444";
          neededForUsers = true;
        };
      };

      nix = {
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];

          # 3rd Party Binary Caches
          extra-substituters = [
            "https://nix-cache.duxlabs.dev" # DMS, Dux Files, Dux Calendar, and Dux Greeter
            "https://cache.manic.systems" # Tack
          ];
          extra-trusted-public-keys = [
            "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="
            "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
          ];
        };

        # Storage Optimization: https://wiki.nixos.org/wiki/Storage_optimization
        optimise = {
          automatic = true;
          dates = [ "01:00" ]; # Daily at 1:00 AM (or next boot)
        };

        # Garbage Collection
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 7d";
        };

        extraOptions = ''
          !include ${config.sops.secrets."ACCESS_TOKENS_STRING".path}
        '';
      };
    };
}
