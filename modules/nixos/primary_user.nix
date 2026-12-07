{
  config,
  lib,
  username,
  ...
}:
{
  # Personal login account (`jrh`). Imported only by hosts where it belongs:
  # the workstations (desktop, laptop) and, until its SMB shares / storage /
  # Syncthing are moved to another account, server.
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
    ]
    # Manage VMs on any host that runs libvirt (virtualization_host.nix).
    ++ lib.optionals config.virtualisation.libvirtd.enable [
      "libvirtd"
      "kvm"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKiRLsg3qCuqZDOa9NRhagjAzkSy2P5bGaDgN2+R4eZl jrh"
    ];
  };
}
