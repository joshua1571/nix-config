{
  inputs,
  ...
}:
{
  # Rex (Superlogical): terminal multiplexer. Runs a personal Rex server as a
  # systemd user service so Rex clients can reach this host remotely
  # (e.g. `rex -S ssh://jrh@<host> ls`).
  imports = [ inputs.rex.homeManagerModules.default ];

  # Installs `rex`, the xterm-rex terminfo entry, and the SSH TERM fallback
  # (relies on programs.ssh.enable from ssh.nix).
  programs.rex.enable = true;

  # Personal server in the `rex` systemd user service. Kept running while
  # logged out via `linger` in modules/nixos/common.nix.
  services.rex.enable = true;
}
