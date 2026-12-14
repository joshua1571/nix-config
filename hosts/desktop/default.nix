{
  pkgs,
  ...
}:

{
  imports = [
    # Secrets
    ../../modules/nixos/agenix.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/auto_upgrade.nix
    ../../modules/nixos/primary_user.nix
    ../../modules/nixos/openssh_server.nix
    ../../modules/nixos/password_manager.nix
    #../../modules/nixos/mullvad_client.nix #This uses options that are unavailable in nixpkgs stable
    ../../modules/nixos/kde.nix
    #../../modules/nixos/local_ai_server.nix
    ../../modules/nixos/steam.nix
    ../../modules/nixos/games_disk.nix
    ../../modules/nixos/obs-studio.nix
    #../../modules/nixos/smb_share_client.nix #This uses options that are unavailable in nixpkgs stable
    ../../modules/nixos/openrgb.nix
    ../../modules/nixos/keychron.nix
    ../../modules/nixos/openlogi.nix
    ../../modules/nixos/email.nix
    ../../modules/nixos/development_environment.nix
    ../../modules/nixos/podman.nix
    ../../modules/nixos/deskflow.nix
    #../../modules/nixos/opensnitch.nix #Broken

    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    extraModprobeConfig = ''
      options mt7921e disable_aspm=1
      # Set the regulatory domain when cfg80211 loads so the Steam Frame
      # adapter can join the headset's 6 GHz link. Deliberately DE, not US:
      # wireless-regdb marks all US 6 GHz as NO-IR, which stops the adapter
      # from associating; DE (ETSI) allows 5945-6425 MHz. A kernel cmdline
      # param applies too early since cfg80211 is a module.
      options cfg80211 ieee80211_regdom=DE
    '';
  };

  #local.deskflow.isServer = true;

  networking = {
    hostName = "desktop";
    networkmanager.enable = true;
  };

  # OpenRGB AMD motherboard
  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  hardware.graphics.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?
}
