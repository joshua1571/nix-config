{
  pkgs,
  lib,
  username,
  ...
}:
{
  # Define a user account. Don’t forget to set a password with ‘passwd’.
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    # Start user services (e.g. the Rex server) at boot and keep them running
    # while logged out.
    linger = true;
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKiRLsg3qCuqZDOa9NRhagjAzkSy2P5bGaDgN2+R4eZl jrh"
    ];
  };

  users.users.jrhassistant = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOwhzK5oGO51sxxR/iCew1sobIEdVwf0PWw55D9+WMSg jrhassistant@macmini.local"
    ];
  };

  security.sudo.extraRules = [
    {
      users = [
        "jrh"
        "jrhassistant"
      ];
      commands = [
        {
          command = "/run/current-system/sw/bin/nix*";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/nix/store/*/bin/switch-to-configuration";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/reboot";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # customise /etc/nix/nix.conf declaratively via `nix.settings`
  nix.settings = {
    trusted-users = [ "@wheel" ];
    # enable flakes globally
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    download-buffer-size = 524288000;
  };

  # do garbage collection weekly to keep disk usage low
  nix.gc = {
    automatic = lib.mkDefault true;
    dates = lib.mkDefault "weekly";
    options = lib.mkDefault "--delete-older-than 30d";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
  };

  # Set your time zone.
  time.timeZone = "America/Los_Angeles";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  services = {
    # Configure keymap in X11
    xserver.xkb = {
      layout = "us";
      variant = "";
    };

    printing.enable = true;

    pipewire = {
      enable = true;
      pulse.enable = true;
    };

    tailscale.enable = true;
    fwupd.enable = true;
  };

  fonts = {
    enableDefaultPackages = true;
    fontconfig.useEmbeddedBitmaps = true;
    packages = with pkgs; [
      #icon fonts
      material-design-icons
      # normal fonts
      noto-fonts
      noto-fonts-color-emoji
      # nerd fonts https://github.com/NixOS/nixpkgs/blob/nixos-24.11/pkgs/data/fonts/nerdfonts/shas.nix
      nerd-fonts.sauce-code-pro
      nerd-fonts.fira-code
    ];
  };

  networking = {
    firewall = {
      enable = true;
      checkReversePath = "loose"; # Required for Tailscale
      #allowedTCPPorts = [ ];
      #allowedUDPPorts = [ ];
    };
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    age
    vim
    wget
    curl
    xz
    zip
    unzip
    sysstat
    lm_sensors # for `sensors` command
    file
    pciutils
    usbutils
    xdg-utils
    cifs-utils
    lsof
    nftables
    iptables
    tcpdump
    ethtool
    dnsutils
    traceroute
    mtr
  ];

}
