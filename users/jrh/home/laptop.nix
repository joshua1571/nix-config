{
  #pkgs,
  ...
}:

{
  imports = [
    ./common.nix
    ./desktop-environment.nix
    ../../../modules/home-manager/herdr.nix
  ];

  #home.packages = [ pkgs.moonlight-qt ];
}
