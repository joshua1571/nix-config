# OpenLogi agent + config for the desktop's Logi Bolt devices.
# Needs modules/nixos/openlogi.nix on the host for the udev rules.
#
# Config (~/.config/openlogi/config.toml) is *seeded*, not managed: the GUI
# saves atomically through symlinks (a store symlink would make every save
# fail) and both GUI and agent write their own metadata into the file. The seed
# below is only installed when the file is absent, so after the first switch
# edit it with the OpenLogi GUI, or delete the file and switch again to reseed.
#
# Devices are keyed by Bolt receiver route (`receiver:<uid>:slot:<n>`), which
# the agent resolves while that entry holds the settings. Re-pairing a device
# to a different slot or receiver changes the key. Get the current values with
# `openlogi list`.
{
  pkgs,
  lib,
  ...
}:
let
  receiver = "receiver:2552f14e70b6ed83";
  mouse = "${receiver}:slot:4"; # MX Master 3S For Business
  keyboard = "${receiver}:slot:3"; # MX Keys (reports as MX Keys Mini, b369)

  seedConfig = pkgs.writeText "openlogi-config.toml" ''
    schema_version = 11

    [app_settings]
    # The agent is started by the systemd user unit below. With this on, the
    # agent writes its own unit under ~/.local/share/systemd/user (pinning a
    # store path that goes stale) and runs `systemctl --user enable` itself.
    launch_at_login = false
    check_for_updates = false
    auto_install_updates = false
    # Required for any button binding to take effect.
    capture_mouse_events = true

    [devices."${mouse}"]
    custom_name = "MX Master 3S"

    # On KDE these call KWin's previousDesktop/nextDesktop over D-Bus.
    [devices."${mouse}".bindings]
    Back = "PreviousDesktop"
    Forward = "NextDesktop"

    [devices."${keyboard}"]
    custom_name = "MX Keys"
    # Keep the keyboard's HID++ 0x4531 platform on Linux (PC modifier order:
    # Ctrl / Super / Alt) instead of the macOS layout. Default, stated for
    # intent. Applied by the agent on connect, so it must be running.
    keep_os_layout = true
  '';
in
{
  home.packages = [ pkgs.openlogi ];

  systemd.user.services.openlogi-agent = {
    Unit = {
      Description = "OpenLogi background agent (Logitech HID++ device control)";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.openlogi}/bin/openlogi-agent";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  home.activation.openlogiSeedConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg="''${XDG_CONFIG_HOME:-$HOME/.config}/openlogi/config.toml"
    if [ ! -e "$cfg" ]; then
      run mkdir -p "$(dirname "$cfg")"
      run install -m 644 ${seedConfig} "$cfg"
    fi
  '';
}
