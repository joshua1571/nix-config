{ pkgs, username, ... }:
{
  # libvirt/QEMU hypervisor. Manage remotely from a client running
  # virtualization_client.nix via qemu+ssh://<user>@<host>/system.
  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        swtpm.enable = true; # TPM support
        runAsRoot = false; # run VMs as user, not root
      };
      allowedBridges = [
        "virbr0"
        "br0"
      ];
    };
    spiceUSBRedirection.enable = true;
  };

  programs.virt-manager.enable = true;

  users.users.${username}.extraGroups = [
    "libvirtd"
    "kvm"
  ];

  environment.systemPackages = with pkgs; [
    libvirt # virsh CLI
    qemu_kvm
  ];

  systemd.tmpfiles.rules = [
    "d /var/lib/libvirt/vms 0771 root libvirtd - -"
  ];
}
