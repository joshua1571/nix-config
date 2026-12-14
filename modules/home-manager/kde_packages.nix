{ pkgs, ... }:
{
  # Graphical sudo prompt, used by the Justfile when there is no terminal
  # (e.g. `! just build` in Claude Code). Takes effect in new login sessions.
  home.sessionVariables.SUDO_ASKPASS = "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";

  home.packages = with pkgs; [
    kdePackages.yakuake
    #kdePackages.kamoso #Error: Marked broken in nixpkgs
    kdePackages.filelight
    kdePackages.kcalc
    kdePackages.koko
    kdePackages.kdeconnect-kde
    kdePackages.ksshaskpass
    kdePackages.kwallet
    kdePackages.kwallet-pam
    kdePackages.plasma-disks
    kdePackages.plasma-browser-integration
    kdePackages.xdg-desktop-portal-kde
    kdePackages.sddm-kcm
    kdePackages.wayland
    kdePackages.wayland-protocols
    kdePackages.krdc
    kdePackages.kclock
    kdePackages.markdownpart
    haruna
    kdiff3
    #kdePackages.kontact
    #kdePackages.kmail
    #kdePackages.korganizer
    #kdePackages.kaddressbook
    #kdePackages.akonadi
    #kdePackages.akonadi-contacts
    #kdePackages.akonadi-calendar
    #kdePackages.akonadi-mime
    #kdePackages.akonadi-search
    #kdePackages.kdepim-runtime
    #kdePackages.kdepim-addons
    #kdePackages.kmailtransport
    #kdePackages.kmail-account-wizard
    #kdePackages.kldap
    #kdePackages.merkuro
  ];
}
