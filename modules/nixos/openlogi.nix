# OpenLogi: local-first companion for Logitech HID++ devices (Logi Options+
# replacement). https://github.com/AprilNEA/OpenLogi
#
# System side only: the package plus its udev rules, which grant the seat user
# access to Logitech hidraw nodes, the mouse evdev node and /dev/uinput. The
# background agent and its config are per-user, see
# modules/home-manager/openlogi.nix.
_: {
  programs.openlogi.enable = true;

  # The agent's input hook re-emits remapped buttons through uinput.
  hardware.uinput.enable = true;
}
