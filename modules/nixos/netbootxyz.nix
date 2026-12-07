_: {
  # netboot.xyz PXE server (TFTP + web UI + asset server) as an OCI container.
  virtualisation.oci-containers.containers.netbootxyz = {
    image = "ghcr.io/netbootxyz/netbootxyz";
    ports = [
      "3000:3000" # Web UI
      "69:69/udp" # TFTP
      "8080:8080" # Asset server (HTTP)
    ];
    volumes = [
      "/var/lib/netbootxyz/config:/config"
      "/var/lib/netbootxyz/assets:/assets"
    ];
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/netbootxyz/config 0755 root root -"
    "d /var/lib/netbootxyz/assets 0755 root root -"
  ];

  networking.firewall = {
    allowedTCPPorts = [
      3000 # netboot.xyz web UI
      8080 # netboot.xyz asset server
    ];
    allowedUDPPorts = [ 69 ]; # netboot.xyz TFTP
  };
}
