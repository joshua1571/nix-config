{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    # Wayland desktop capture for Remote Play / Steam Frame streaming requires
    # PipeWire; without it streams have audio but no video.
    package = pkgs.steam.override { extraArgs = "-pipewire"; };
    remotePlay.openFirewall = true;
    gamescopeSession.enable = true;
  };
  hardware.steam-hardware.enable = true;

  # SteamVR (vrserver/vrlink) requests realtime thread priority via rtkit;
  # without it, it logs RtkitSetThreadPriority failures and runs at normal
  # priority, which risks stutter and dropped frames.
  security.rtkit.enable = true;

  # Steam uses iw to manage the Steam Frame wireless adapter.
  environment.systemPackages = [ pkgs.iw ];

  services.udev.extraRules = ''
        # Steam Controller
        SUBSYSTEM=="usb", ATTRS{idVendor}=="28de", MODE="0666"
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="28de", MODE="0666"

    	  # Steam Controller Bluetooth
        SUBSYSTEM=="input", ATTRS{name}=="Steam Controller", MODE="0666"
  '';
}
