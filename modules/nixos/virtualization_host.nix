{ pkgs, ... }:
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

  # Human accounts get libvirtd/kvm: localadmin in hosts/admin, jrh in
  # primary_user.nix. jrhassistant is deliberately excluded: libvirtd access is
  # root-equivalent (a VM can mount host disks), so agents manage VMs only
  # through merged config applied by nixos-upgrade.

  environment.systemPackages = with pkgs; [
    libvirt # virsh CLI
    qemu_kvm
  ];

  systemd.tmpfiles.rules = [
    "d /var/lib/libvirt/vms 0771 root libvirtd - -"
  ];
}
