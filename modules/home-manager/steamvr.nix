{
  config,
  ...
}:

{
  # Make SteamVR the default OpenXR runtime so OpenXR titles find it (and
  # SteamVR stops warning that it isn't the default). steamxr_linux64.json is
  # installed by Steam at runtime, so link to it out of the store; the link
  # dangles until SteamVR is installed.
  xdg.configFile."openxr/1/active_runtime.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.local/share/Steam/steamapps/common/SteamVR/steamxr_linux64.json";
}
