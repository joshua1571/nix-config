# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

All commands are run via `just` from the repo root:

| Command | Description |
|---|---|
| `just build` | Rebuild and switch the current host (`nixos-rebuild switch --flake '.#'`) |
| `just dry` | Dry-build and dry-activate to verify the flake compiles without applying |
| `just fmt` | Format all `.nix` files with `nixfmt` |
| `just lint` | Lint all `.nix` files with `statix` |
| `just up` | Update all flake inputs (`nix flake update`) |
| `just gc` | Garbage collect nix store entries older than 7 days |
| `just clean` | Wipe system profile generations older than 7 days |
| `just repl` | Open a nix repl scoped to the flake |

To build a specific host: `sudo nixos-rebuild switch --flake '.#<hostname>'`
Hosts: `laptop`, `desktop`, `server`, `admin`, `htpc`

## Architecture

### Flake structure

`flake.nix` is the entry point. It defines `nixosConfigurations` for `laptop`, `desktop`, `server`, `admin` (and a commented-out `htpc`). `desktop`, `server` and `admin` use stable nixpkgs (`nixos-26.11`); `laptop` uses `nixos-unstable`. Each host receives a set of `specialArgs` (`username`, `system`, `inputs`, and feature flags) threaded through to every module.

Feature flags passed via `specialArgs`:
- `desktop-environment` — enables KDE, browser, graphical apps
- `game-streaming-client` / `game-streaming-server` — game streaming modules
- `emulation` — emulation packages

### Module layers

**NixOS modules** (`modules/nixos/`) are system-level and imported directly into host configs. Every host imports `common.nix` (`jrhassistant` agent account, nix settings, firewall, base packages, tailscale, fonts). The personal `jrh` account lives in `primary_user.nix` and is imported only by laptop, desktop, htpc and (for now) server; `admin` has no `jrh` and sets `username = "jrhassistant"`.

**Home-manager modules** (`modules/home-manager/`) are user-level. `jrh` gets the base set (bash, git, nixvim, tmux, cli tools, rex server). Every host also gets `users/jrhassistant/home.nix` (bash, ssh, git, rex server) so agents can connect via Rex. Desktop hosts additionally get browser, KDE, graphical apps, and terminal via `lib.optionals desktop-environment`.

**Host configs** (`hosts/<name>/default.nix`) compose modules for that machine. They contain minimal host-specific settings (hostname, stateVersion, hardware flags) and an `imports` list.

### Host specifications

The repo-root `README.md` has a section per host describing its intended hardware, services, networking, secrets, and known gaps. Treat that section as the source of truth for *what* a host should do; treat the nix modules as the implementation. When asked to work on a host, read its section in `README.md` first and reconcile drift before adding new features.

### Deploys

Every host imports `modules/nixos/auto_upgrade.nix`: `system.autoUpgrade` switches to `github:joshua1571/nix-config#<hostname>` (`main`) daily, and a polkit rule lets `jrhassistant` run `systemctl start nixos-upgrade.service`. `jrhassistant` is intentionally not in `wheel` (no sudo, not a Nix trusted user). As an agent: build with `nixos-rebuild build --flake .#<host>`, open a PR, and only trigger `nixos-upgrade` after it is merged. Don't add sudo rules or root-equivalent groups (e.g. `libvirtd`, `docker`) for `jrhassistant` to work around this; on `admin`, VMs are managed only through merged config in the separate OpenTofu repo (not via NixVirt or other Nix VM definitions here).

### Secrets (agenix)

Encrypted secrets live in `secrets/*.age`. The decryption key registry is `secrets.nix` at the **repo root** (not inside `secrets/`) — agenix requires this for the CLI to work (`agenix -e secrets/<file>.age` from repo root).

`modules/nixos/agenix.nix` installs the agenix CLI package on each host. Each module that needs a secret declares it via `age.secrets.<name>.file = ...` pointing into `secrets/`.

### Server services

The server runs a self-hosted media/automation stack, all defined as individual modules in `modules/nixos/`:

- **Media**: `jellyfin.nix`, `navidrome.nix`, `immich.nix`
- **Arr stack**: `radarr.nix`, `sonarr.nix`, `lidarr.nix`, `prowlarr.nix`
- **Requests**: `jellyseerr.nix`
- **Downloads**: `qbittorrent.nix` — traffic kill-switched to `tailscale0` via nftables; web UI only on tailscale (port 8080)
- **Reverse proxy**: `nginx.nix` — HTTPS via Tailscale cert (`server_name _` catch-all), exposed only on `tailscale0:443`. Tailscale hostname read at runtime from agenix secret. LAN-accessible services (Jellyfin, Navidrome, Jellyseerr, Homepage) remain on their original ports via `openFirewall = true`.
- **Dashboard**: `homepage-dashboard.nix`

### Storage layout

The server has two ZFS pools: `tank` (bulk storage) and `fasttank` (faster storage). Datasets use native ZFS mountpoints (not `fileSystems` entries in `hardware-configuration.nix`).

`tank` datasets (mountpoint matches dataset name):
- `tank/backups` — backups root
  - `tank/backups/desktop` — desktop backups
  - `tank/backups/laptop` — laptop backups
  - `tank/backups/macbookpro` — macbook pro backups
- `tank/media` — media files (movies, tv, music, books, games)
- `tank/personal` — personal files (photos, documents, downloads, development)

`fasttank` datasets (mountpoint matches dataset name):
- `fasttank/containers` — docker data root

Do **not** add ZFS datasets to `hardware-configuration.nix` — they are managed via native ZFS mountpoints.

### Nixvim

See `docs/nixvim_documentation.md` for file layout and keymap conventions.
