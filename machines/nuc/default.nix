{ inputs, user, src, nixpkgs-config }:

let
  system = "x86_64-linux";
  hostname = "nuc";
  pkgs = import inputs.nixpkgs-unstable {
    inherit system;
    config = nixpkgs-config;
  };
in
inputs.nixpkgs-unstable.lib.nixosSystem {
  inherit system;
  specialArgs = {
    inherit system user src hostname;
    unstable-pkgs = pkgs;
    home-manager = inputs.home-manager-unstable;
    inherit (inputs) neovim-flake;
  };
  modules = [
    inputs.determinate.nixosModules.default
    ../../modules/nixos
    ../../modules/home-manager
    ./hardware-configuration.nix

    {
      networking.hostName = hostname;

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      services.tailscale = {
        enable = true;
        openFirewall = true;
      };

      # Single node k3s cluster. Ingress and load balancing are handled by the
      # Tailscale operator, so the bundled traefik and servicelb are disabled.
      services.k3s = {
        enable = true;
        role = "server";
        disable = [ "traefik" "servicelb" ];
        extraFlags = [
          "--write-kubeconfig-mode=0640"
          "--write-kubeconfig-group=wheel"
        ];
      };

      # Allow pods to reach host services such as the API server and kubelet.
      networking.firewall.trustedInterfaces = [ "cni0" ];

      environment.variables.KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";

      # Personal Rex server as a systemd user service. Lingering (set on the
      # user below) keeps it running while logged out.
      home-manager.users.${user} = {
        imports = [ inputs.rex.homeManagerModules.default ];
        services.rex = {
          enable = true;
          tailscale.enable = true;
        };
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
        };
      };

      users.users.${user} = {
        linger = true;
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFYL0uzsYj0LjiY1XcMgXPMTHmSfw15jG4PdjBw+VJq7"
        ];
      };

      # Preserve the version used for the initial installation.
      system.stateVersion = "26.11";
    }
  ];
}
