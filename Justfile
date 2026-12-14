### Justfile for nix operations
### https://github.com/ryan4yin/nix-config/blob/main/Justfile

# sudo that falls back to a graphical password prompt (SUDO_ASKPASS, e.g.
# ksshaskpass on KDE hosts) when there is no terminal to read one from, such as
# `! just build` inside Claude Code. With a terminal it prompts as usual.
sudo := 'sudo $([ -t 0 ] || [ -z "${SUDO_ASKPASS:-}" ] || echo -A)'

# List all the just commands
default:
    @just --list

# Update all the flake inputs
[group('build')]
up:
  nix flake update

# Attempt a dry build of the current host
[group ('build')]
dry:
  nixos-rebuild dry-build --flake '.#' --show-trace

# SUDO: Rebuild your system, activate the new generation immediately and make it the default boot option
[group ('build')]
build:
  {{sudo}} nixos-rebuild switch --flake '.#'

# Manual deploys from this checkout. Hosts normally update themselves from
# `main` (nixos-upgrade, daily 04:00), so a manual deploy of anything not yet
# merged is reverted at the next auto-upgrade. Use these to test a branch on
# a host, to bootstrap one, or when auto-upgrade is broken.
#
# Logs in as a human account (agents never deploy this way): `localadmin` on
# admin and the nodes (no jrh there, uses ~/.ssh/id_localadmin), `jrh`
# everywhere else.
# Override with a second argument, e.g. `just deploy server someuser`.
# Builds on the target and prompts for that user's sudo password.

# nixos-rebuild only ships with NixOS; elsewhere (e.g. the Mac) run it from
# this flake's pinned nixpkgs.
nixos_rebuild := if os() == "linux" { "nixos-rebuild" } else { "nix run --inputs-from . nixpkgs#nixos-rebuild --" }

# Deploy a remote host over SSH (builds on the target). Usage: just deploy server [USER]
[group ('build')]
deploy HOST USER=(if HOST =~ '^(admin|node[0-9]+)$' { "localadmin" } else { "jrh" }):
  NIX_SSHOPTS="{{ if USER == "localadmin" { "-i $HOME/.ssh/id_localadmin -o IdentitiesOnly=yes" } else { "" } }}" \
    {{nixos_rebuild}} switch --flake '.#{{HOST}}' \
      --target-host {{USER}}@{{HOST}} \
      --build-host {{USER}}@{{HOST}} \
      --sudo \
      --ask-sudo-password

# Dry-run a remote deploy (build + activation script only, no switch). Usage: just deploy-dry server [USER]
[group ('build')]
deploy-dry HOST USER=(if HOST =~ '^(admin|node[0-9]+)$' { "localadmin" } else { "jrh" }):
  NIX_SSHOPTS="{{ if USER == "localadmin" { "-i $HOME/.ssh/id_localadmin -o IdentitiesOnly=yes" } else { "" } }}" \
    {{nixos_rebuild}} dry-activate --flake '.#{{HOST}}' \
      --target-host {{USER}}@{{HOST}} \
      --build-host {{USER}}@{{HOST}} \
      --sudo \
      --ask-sudo-password

# Deploy all remote hosts sequentially (the laptop is local: use `just build`)
[group ('build')]
deploy-all:
  just deploy desktop
  just deploy server
  just deploy admin
  just deploy node1
  just deploy node2

# Attempt to build flake for all configurations
[group('checks')]
check:
  ./scripts/checks.sh flake-check

# Check formatting on all code
[group('checks')]
fmt:
  ./scripts/checks.sh fmt

#Format a file using nixfmt
[group('checks')]
fmt-file file:
	nix run nixpkgs#nixfmt -- {{file}}

# Lint all code
[group('checks')]
lint:
  ./scripts/checks.sh lint

# Check for dead code still present in the repo
[group('checks')]
dead:
  ./scripts/checks.sh dead

# Run all checks (same as CI and the pre-commit hook)
[group('checks')]
check-all:
  ./scripts/checks.sh all



# List all generations of the system profile
[group('cleanup')]
history:
  nix profile history --profile /nix/var/nix/profiles/system

# SUDO: Remove all system generations older than 7 days
[group('cleanup')]
clean-system:
  {{sudo}} nix profile wipe-history --profile /nix/var/nix/profiles/system  --older-than 7d

# Remove all home-manager generations older than 7 days
[group('cleanup')]
clean-home:
  nix profile wipe-history --profile "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/home-manager" --older-than 7d

# Garbage collect all unused nix store entries older than 7 days
[group('cleanup')]
gc-system:
  # garbage collect all unused nix store entries(system-wide)
  nix-collect-garbage --delete-older-than 7d

# Garbage collect all unused home-manager nix store entries older than 7 days
[group('cleanup')]
gc-home:
  # garbage collect all unused nix store entries(for the user - home-manager)
  # https://github.com/NixOS/nix/issues/8508
  nix-collect-garbage --delete-older-than 7d


[group('diagrams')]
png:
	# create png files for all plantuml diagrams in diagrams/ folder
	plantuml --png --check-before-run --no-error-image --stop-on-error diagrams/

