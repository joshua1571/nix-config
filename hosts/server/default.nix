{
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
    ../../modules/nixos/openssh_server.nix

    # Server
    ../../modules/nixos/zfs.nix
    ../../modules/nixos/smb_share_server.nix
    ../../modules/nixos/mullvad.nix

    # Reverse Proxy
    ../../modules/nixos/nginx.nix

    # Authentication
    ../../modules/nixos/lldap.nix
    ../../modules/nixos/authelia.nix

    # Self Hosted Services
    ../../modules/nixos/homepage-dashboard.nix
    ../../modules/nixos/jellyfin.nix
    ../../modules/nixos/navidrome.nix
    ../../modules/nixos/immich.nix
    ../../modules/nixos/radarr.nix
    ../../modules/nixos/sonarr.nix
    ../../modules/nixos/qbittorrent.nix
    ../../modules/nixos/prowlarr.nix
    ../../modules/nixos/lidarr.nix
    ../../modules/nixos/jellyseerr.nix
    ../../modules/nixos/flaresolverr.nix
    ../../modules/nixos/nextcloud.nix
    ../../modules/nixos/freshrss.nix

    # Monitoring
    ../../modules/nixos/ntfy.nix
    ../../modules/nixos/gatus.nix
    ../../modules/nixos/notify-failure.nix
    ../../modules/nixos/zfs-health-check.nix
    ../../modules/nixos/prometheus.nix
    ../../modules/nixos/alertmanager.nix
    ../../modules/nixos/grafana.nix

    # Storage layout
    ./storage.nix

    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  networking = {
    hostName = "server";
    networkmanager.enable = true;
  };

  # 8 GiB swap file on the root ext4 partition. Prevents hard OOM crashes
  # by giving the kernel room to page out idle services under memory pressure.
  swapDevices = [
    {
      device = "/swapfile";
      size = 8192;
    }
  ];

  hardware.graphics.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
