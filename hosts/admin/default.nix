{
  pkgs,
  ...
}:

{
  imports = [
    # Secrets
    ../../modules/nixos/agenix.nix

    # Common
    ../../modules/nixos/common.nix
    ../../modules/nixos/auto_upgrade.nix
    ../../modules/nixos/openssh_server.nix

    # Admin / homelab infrastructure
    ../../modules/nixos/virtualization_host.nix
    ../../modules/nixos/netbootxyz.nix

    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # Break-glass account carried over from the original (non-flake) install.
  # Last resort only: day-to-day access and agents use jrhassistant.
  # In libvirtd/kvm so a human can manage VMs directly when needed.
  users.users.localadmin = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "libvirtd"
      "kvm"
    ];
    # Dedicated key (~/.ssh/id_localadmin) for manual `just deploy admin`;
    # remove this line to revoke SSH access (console login still works).
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKvJSnWXvoj9NmnGB9m+KB1Te9SSPHNFABkUi57JtcJ9 localadmin@admin"
    ];
  };

  # Infrastructure-as-code / provisioning tooling
  environment.systemPackages = with pkgs; [
    git
    opentofu
    ansible
    ansible-lint
    sshpass # needed for ansible when bootstrapping before SSH keys are set up
    jq
    yq-go
    cdrtools # provides `mkisofs` — required by libvirt_cloudinit_disk
    xorriso # cloud-init ISO generation
  ];

  # --- Bridge for libvirt VMs; host also lives on it ---
  networking = {
    hostName = "admin";
    domain = "homelab.internal";

    networkmanager.enable = true;

    useDHCP = false; # disable the global default
    useNetworkd = true; # use systemd-networkd (cleaner for bridges)

    bridges.br0.interfaces = [ "eno1" ];

    interfaces = {
      # The physical NIC is a bridge slave and must be unconfigured at L3.
      eno1.useDHCP = false;

      br0 = {
        useDHCP = true;
        ipv4.addresses = [
          {
            address = "10.0.10.10";
            prefixLength = 24;
          }
        ];
      };
    };

    defaultGateway = {
      address = "10.0.10.1";
      interface = "br0";
    };

    nameservers = [ "10.0.10.1" ];

    # SSH (22) is opened by openssh_server.nix; libvirt punches its own holes
    # for VM traffic.
    firewall.allowedTCPPorts = [
      16509 # libvirtd (virt-manager remote connections)
    ];
  };

  systemd.network.wait-online.anyInterface = true;

  # This option defines the first version of NixOS you have installed on this
  # particular machine. Do NOT change it after the initial install.
  system.stateVersion = "26.05"; # Did you read the comment?
}
