{
  pkgs,
  ...
}:

{
  imports = [
    ./common.nix
    ./desktop-environment.nix
    ../../../modules/home-manager/openlogi.nix
  ];

  home.packages = [ pkgs.ryubing ];
}
