{
  description = "Home Manager configuration of mikael";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    darwin = {
      url = "github:lnl7/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-unstable = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    neovim-flake.url = "github:mikael-lindstrom/neovim-flake";

    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
  };

  outputs = inputs@{ self, ... }:
    let
      user = "mikael";
      system = "aarch64-darwin";
      nixpkgs-config = {
        allowUnfreePredicate = pkg: inputs.nixpkgs.lib.getName pkg == "claude-code";
      };
      pkgs = import inputs.nixpkgs {
        inherit system;
        config = nixpkgs-config;
      };
      unstable-pkgs = import inputs.nixpkgs-unstable {
        inherit system;
        config = nixpkgs-config;
      };
      src = self;

    in
    {
      formatter.aarch64-darwin = inputs.nixpkgs.legacyPackages.aarch64-darwin.nixpkgs-fmt;
      formatter.x86_64-linux = inputs.nixpkgs.legacyPackages.x86_64-linux.nixpkgs-fmt;

      darwinConfigurations = {
        "Mikaels-MacBook-Pro" = import ./machines/mikaels-macbook-pro { inherit inputs user system pkgs unstable-pkgs src; };
        "Mikael-Aidn" = import ./machines/mikael-aidn { inherit inputs user system pkgs unstable-pkgs src; };
        "Mikaels-Virtual-Machine" = import ./machines/mikaels-virtual-machine { inherit inputs user system pkgs unstable-pkgs src; };
      };

      nixosConfigurations = {
        nuc = import ./machines/nuc { inherit inputs user src nixpkgs-config; };
      };
    };
}
