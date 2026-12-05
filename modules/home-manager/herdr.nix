{
  pkgs,
  ...
}:
{
  # Herdr: coding-agent multiplexer. `herdr` is the terminal UI,
  # `herdr-core` the persistent backend (`hc`), `herdr-desktop` the GUI app.
  home.packages = with pkgs; [
    herdr
    herdr-core
    herdr-desktop
  ];
}
