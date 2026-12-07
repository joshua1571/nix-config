{
  pkgs,
  ...
}:
{
  # Herdr: coding-agent multiplexer. `herdr` is the terminal UI and
  # `herdr-core` the persistent backend (`hc`). The GUI app, `herdr-desktop`,
  # is in graphical_applications.nix so headless hosts don't pull it in.
  home.packages = with pkgs; [
    herdr
    herdr-core
  ];
}
