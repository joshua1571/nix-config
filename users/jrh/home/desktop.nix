{
  pkgs,
  ...
}:

{
  imports = [
    ./common.nix
    ./desktop-environment.nix
    ../../../modules/home-manager/openlogi.nix
    ../../../modules/home-manager/steamvr.nix
  ];

  home.packages = [ pkgs.ryubing ];
}
