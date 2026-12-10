{
  description = "Minimal finix flake";

  nixConfig = {
    substituters = [
      "https://cache.nixos.org/"
      "https://mrn157.cachix.org/"
      "https://finix.cachix.org/"
      "https://cache.lantian.pub/lantian"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "mrn157.cachix.org-1:6bbBYkXBDwcPDtffeN+83a1/QqnuHVmS1Ubg2qXPE1A="
      "finix.cachix.org-1:0ejikHDeCp0UErsduUUHcg9IJczY2/h2e5132Z/As/c="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    ];
    # Added due to my system lagging insanely when compiling
    cores = 2;
    max-jobs = 2;
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";
    finix.url = "github:finix-community/finix?ref=main";

    # NVChad
    nix4nvchad = {
      url = "github:nix-community/nix4nvchad";
    };

    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      # Do not override its nixpkgs input, otherwise there can be mismatch between patches and kernel version
    };

    # Spicetify

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    # PineconeMC
    pineconemc.url = "github:ElyPrismLauncher/Launcher";

    # Hjem
    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hjem-rum = {
      url = "github:snugnug/hjem-rum";
      # You may want hjem-rum to use your defined nixpkgs input to
      # minimize redundancies.
      inputs.nixpkgs.follows = "nixpkgs";
      # Same goes for hjem, to avoid discrepancies between the version
      # you use directly and the one hjem-rum uses.
      inputs.hjem.follows = "hjem";
    };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zen Browser
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    finix-community-modules = {
      url = "github:finix-community/community-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    terminal-wakatime = {
      url = "github:hackclub/terminal-wakatime";
    };

  };

  outputs = inputs@{ self, nixpkgs, finix, home-manager, ... }: 
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          inputs.nix-cachyos-kernel.overlays.pinned

          # Lix Package Manager
          (final: prev: {
            inherit (prev.lixPackageSets.stable)
              nixpkgs-review
              nix-eval-jobs
              nix-fast-build
              colmena
            ;
          })
        ];
      };
      pkgs-stable = import inputs.nixpkgs-stable {
        inherit system;
      };
      lib-stable = inputs.nixpkgs-stable.lib;

      specialArgs = {
        modulesPath = toString nixpkgs + "/nixos/modules";
        inherit system;
        inputs = inputs // {
          pkgs-stable = pkgs-stable;
        };
      };

      extraSpecialArgs = { inherit inputs pkgs; };  # <- passing inputs to the attribute set for home-manager
    in {

      # Packages to cache to cachix
      packages.${system} = {
        pineconemc = inputs.pineconemc.packages."${system}".default;
      };



      nixosConfigurations.hp = finix.lib.finixSystem {
        inherit (pkgs) lib;

        modules = with finix.nixosModules; [
          {
            nixpkgs.pkgs = nixpkgs.lib.mkDefault pkgs;
          }
          (./finix/configuration.nix)
          flatpak
          nix-daemon
          openssh
          sysklogd
          limine
          sudo
          polkit
          getty
          bash
          dhcpcd
          iwd
          niri
          hyprland
          bluetooth
          rtkit
          xwayland-satellite
          chronyd
          fwupd
          brightnessctl
          mangowc
          pipewire
          wireplumber
          autologin
          inputs.spicetify-nix.nixosModules.default
          inputs.hjem.finixModules.default

          # Community Modules
          inputs.finix-community-modules.nixosModules.nix-ld
        ];

        inherit specialArgs;
      };
    };
}
