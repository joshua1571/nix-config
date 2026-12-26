{ pkgs, ... }:
{
  # Sign in once per machine with `codex login` (ChatGPT subscription). Codex
  # manages ~/.codex itself, so its config and tokens are not declared here.
  home.packages = [ pkgs.codex ];
}
