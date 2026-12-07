{
  pkgs,
  lib,
  ...
}:
{
  # Agent account present on every host. Agents log in as this user (via SSH /
  # Rex) to build and update the host. Its home-manager config, including the
  # Rex server, lives in users/jrhassistant/home.nix.
  users.users.jrhassistant = {
    isNormalUser = true;
    # Keep the Rex server user service running while logged out.
    linger = true;
    extraGroups = [ "wheel" ];
    # Dedicated key (~/.ssh/id_jrhassistant), separate from jrh's, so agent
    # access can be revoked by removing just this line.
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOwhzK5oGO51sxxR/iCew1sobIEdVwf0PWw55D9+WMSg jrhassistant@macmini.local"
    ];
  };

  # System-wide /etc/gitconfig. `sudo nixos-rebuild` evaluates the flake as
  # root, and git/Nix refuse a checkout owned by another user unless it is
  # marked safe. Trusts any repo under jrhassistant's home (the `/*` suffix
  # needs git >= 2.46).
  programs.git = {
    enable = true;
    config.safe.directory = [ "/home/jrhassistant/*" ];
  };

  security.sudo = {
    extraConfig = ''
      Defaults timestamp_timeout=60
      Defaults timestamp_type=global
    '';

    # Agents may rebuild the host without a password; everything else still
    # needs one. Expand this list as needed. Note: nixos-rebuild can activate
    # any configuration, so this is effectively root for jrhassistant.
    extraRules = [
      {
        users = [ "jrhassistant" ];
        commands = [
          {
            command = "/run/current-system/sw/bin/nixos-rebuild";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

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
