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
    ../../modules/nixos/primary_user.nix
    ../../modules/nixos/email.nix
    ../../modules/nixos/openssh_server.nix
    ../../modules/nixos/password_manager.nix
    ../../modules/nixos/keychron.nix
    #../../modules/nixos/mullvad_client.nix
    ../../modules/nixos/development_environment.nix
    ../../modules/nixos/podman.nix
    ../../modules/nixos/virtualization_client.nix
    ../../modules/nixos/deskflow.nix
    ../../modules/nixos/kde.nix
    ../../modules/nixos/obs-studio.nix
    #../../modules/nixos/smb_share_client.nix
    ../../modules/nixos/steam.nix

    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    # The ESP is only 256M and shared with Windows/Fedora; each generation's
    # kernel+initrd is ~43M, so keep only a couple of boot entries.
    loader.systemd-boot.configurationLimit = 2;
    extraModprobeConfig = ''
      options mt7921e disable_aspm=1
    '';
  };

  networking = {
    hostName = "laptop";
    networkmanager.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  hardware.graphics.enable = true;

  services = {
    libinput.enable = true; # enable touchpad

    # Use the homelab subnet route advertised by the unifi host. Laptop only:
    # hosts already on that subnet would send local traffic via Tailscale.
    tailscale.extraSetFlags = [ "--accept-routes" ];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?
}
