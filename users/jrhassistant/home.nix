{
  pkgs,
  ...
}:

# Home-manager config for the agent account. Deliberately minimal: enough for
# an agent to connect over SSH / Rex, clone this repo and rebuild the host.
{
  home = {
    username = "jrhassistant";
    homeDirectory = "/home/jrhassistant";
    stateVersion = "26.11";
    packages = [ pkgs.git ];
  };

  programs.home-manager.enable = true;

  imports = [
    ../../modules/home-manager/bash.nix
    ../../modules/home-manager/herdr.nix
    ../../modules/home-manager/rex.nix
    ../../modules/home-manager/ssh.nix
  ];
}
