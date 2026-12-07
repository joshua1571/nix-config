_:

{
  imports = [
    # Secrets
    ../../modules/nixos/agenix.nix

    # Common
    ../../modules/nixos/common.nix
    ../../modules/nixos/auto_upgrade.nix
    ../../modules/nixos/openssh_server.nix

    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # Break-glass account carried over from the original (non-flake) install.
  # Last resort only: day-to-day access and agents use jrhassistant.
  users.users.localadmin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    # Same dedicated key as admin (~/.ssh/id_localadmin) for manual
    # `just deploy node1`; remove this line to revoke SSH access (console
    # login still works).
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKvJSnWXvoj9NmnGB9m+KB1Te9SSPHNFABkUi57JtcJ9 localadmin@admin"
    ];
  };

  networking = {
    hostName = "node1";
    networkmanager.enable = true;
  };

  # This option defines the first version of NixOS you have installed on this
  # particular machine. Do NOT change it after the initial install.
  system.stateVersion = "26.05"; # Did you read the comment?
}
