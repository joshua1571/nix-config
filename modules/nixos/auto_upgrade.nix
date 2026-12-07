{ config, ... }:
{
  # Pull-based deploys: the host only ever switches to what is on `main` in
  # the GitHub repo. Agents (jrhassistant) build changes unprivileged, open a
  # PR, and once it is merged may trigger this unit — they cannot choose what
  # configuration gets activated.
  system.autoUpgrade = {
    enable = true;
    flake = "github:joshua1571/nix-config#${config.networking.hostName}";
    operation = "switch";
    dates = "04:00";
    randomizedDelaySec = "45min";
    persistent = true; # catch up after the machine was off/asleep
    allowReboot = false;
  };

  # Let jrhassistant start (only start) the upgrade unit without a password:
  #   systemctl start nixos-upgrade.service
  security.polkit = {
    enable = true;
    extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id == "org.freedesktop.systemd1.manage-units" &&
            action.lookup("unit") == "nixos-upgrade.service" &&
            action.lookup("verb") == "start" &&
            subject.user == "jrhassistant") {
          return polkit.Result.YES;
        }
      });
    '';
  };
}
