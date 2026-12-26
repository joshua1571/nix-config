# nix-config

NixOS + home-manager flake for six hosts: `laptop`, `desktop`, `server`, `admin`, `node1`, `node2`.

## Commands

Run from repo root via `just`:

| Command | Description |
|---|---|
| `just build` | `nixos-rebuild switch --flake '.#'` on current host |
| `just dry` | Dry-build / dry-activate to verify the flake compiles |
| `just fmt` | Format all `.nix` files with `nixfmt` |
| `just lint` | Lint all `.nix` files with `statix` |
| `just up` | `nix flake update` |
| `just gc` | GC nix store entries older than 7 days |
| `just clean` | Wipe system profile generations older than 7 days |
| `just repl` | Open a nix repl scoped to the flake |

Build a specific host: `sudo nixos-rebuild switch --flake '.#<hostname>'`.

## Architecture

### Flake

`flake.nix` defines the active `nixosConfigurations`. All hosts but
`laptop` are on stable nixpkgs (`nixos-26.11`); `laptop` is on `nixos-unstable`. Each host receives `specialArgs`
(`username`, `system`, `inputs`, feature flags) threaded through every module.

Feature flags:
- `desktop-environment` — KDE, browser, graphical apps
- `game-streaming-client` / `game-streaming-server`
- `emulation`

### Module layers

- **NixOS modules** (`modules/nixos/`) — system-level. Every host imports
  `common.nix` (`jrhassistant` agent account, nix settings, firewall, base
  packages, tailscale, fonts).
- **Home-manager modules** (`modules/home-manager/`) — user-level. `jrh` gets
  the base set (bash, git, nixvim, tmux, cli tools, rex server); desktop hosts add
  browser, KDE, graphical apps, and terminal via `lib.optionals
  desktop-environment`.

### Users

| User | Hosts | Purpose |
|---|---|---|
| `jrh` | laptop, desktop (later the Mac mini); server until its SMB / storage / Syncthing ownership moves | Personal login. Defined in `modules/nixos/primary_user.nix`, home in `users/jrh/home/`. |
| `jrhassistant` | every host | Agent account: agents log in over SSH / Rex to build and update the host. Defined in `common.nix`; home in `users/jrhassistant/home.nix` (bash, ssh, git, Rex server, lingering). Own SSH key (`~/.ssh/id_jrhassistant`) so it can be revoked independently. Not in `wheel`: no sudo, not a trusted Nix user; may start `nixos-upgrade.service` and read the journal. |
| `localadmin` | admin, node1, node2 | Break-glass local account kept from the original install; last resort only. SSH only with its own key (`~/.ssh/id_localadmin`, shared across these hosts), used by `just deploy <host>`. |
- **Host configs** (`hosts/<name>/default.nix`) — compose modules for that
  machine. Minimal host-specific settings + an `imports` list.

### Deploys (agents)

Hosts are pull-based (`modules/nixos/auto_upgrade.nix`): `nixos-upgrade.service`
switches to `github:joshua1571/nix-config#<hostname>` (i.e. `main`) daily at
04:00 (+ up to 45 min jitter, catch-up after sleep) and never reboots.

Agent workflow as `jrhassistant`:
1. `nixos-rebuild build --flake .#<host>` in its own clone (no root needed).
2. Push a branch and open a PR; a human reviews and merges.
3. `systemctl start nixos-upgrade.service` to apply `main` now (allowed by a
   polkit rule; start only). Check with `journalctl -u nixos-upgrade`.

### Secrets (agenix)

Encrypted secrets live in `secrets/*.age`. The decryption key registry is
`secrets.nix` at the **repo root** (agenix requires this — run
`agenix -e secrets/<file>.age` from repo root). `modules/nixos/agenix.nix`
installs the CLI on each host; modules that consume a secret declare it via
`age.secrets.<name>.file = ...`.

### Nixvim

See [`docs/nixvim_documentation.md`](./docs/nixvim_documentation.md).

## Docs

- [`docs/nixvim_documentation.md`](./docs/nixvim_documentation.md) — nixvim layout and keymap conventions.
- [`docs/freshrss_recovery.md`](./docs/freshrss_recovery.md) — how to unstick FreshRSS if the SSO HTTP-auth path locks you out.
- [`docs/troubleshooting/`](./docs/troubleshooting) — dated incident writeups.

## Hosts

Each host section below is the source of truth for *what* the host should do.
The nix modules under `hosts/<name>/` and `modules/` are the implementation.
To close drift, ask an agent something like:

> Reconcile hosts/server with the server section of README.md. List drift first
> (spec items not implemented, modules not in spec), then propose changes.

---

### `laptop` — portable workstation, game-streaming client

**Hardware**
- Storage: LUKS-encrypted root (see `hardware-configuration.nix`)
- Wifi: MediaTek mt7921e (ASPM disabled via `extraModprobeConfig` for stability)
- Bluetooth: on, powers up at boot
- Input: touchpad (libinput)
- Kernel: `linuxPackages_latest`

**Composition**
- NixOS: see `hosts/laptop/default.nix`
- Home-manager (`users/jrh/home/laptop.nix`): `common.nix` + `desktop-environment.nix` + `herdr.nix` + `pkgs.moonlight-qt`

**Functionality**
- KDE Plasma, `jrh` user (from `primary_user.nix`)
- SSH server, GnuPG agent, OBS Studio
- SMB **client** (mounts `server` shares)
- Game-streaming client (receives from `desktop`)
- Tailscale (from `common.nix`)

**Networking** — Tailscale client, accepting the homelab subnet route advertised
by the `unifi` host; LAN port 22 (SSH); no extra tailscale-only ports.

**Secrets** — none directly; inherits `common.nix` / `agenix.nix`.

---

### `desktop` — workstation, game-streaming server, emulation

**Hardware**
- CPU: AMD Ryzen 9 5900X
- GPU: AMD Radeon RX 6800 XT
- RAM: 64 GB
- Storage: root (see `hardware-configuration.nix`); games disk via
  `modules/nixos/games_disk.nix`; unmanaged Windows disk on `/dev/sda` (256 GB)
- Wifi: MediaTek mt7921e (ASPM disabled)
- Wired: Realtek RTL8125 2.5GbE (rev 05)
- Bluetooth: on, powers up at boot
- Kernel: `linuxPackages_latest`
- Peripherals: Ducky One 2 Mini kbd, Glorious Model D Wireless mouse,
  Taotronics TT-BA014 audio, Sennheiser Profile mic, Gamesir Cyclone 2 controller,
  Logitech MX Keys (Mini) + MX Master 3S on a Logi Bolt receiver

**Composition**
- NixOS: see `hosts/desktop/default.nix`
- Home-manager (`users/jrh/home/desktop.nix`): `common.nix` + `desktop-environment.nix` + `herdr.nix` + `openlogi.nix` + `pkgs.ryubing`

**Functionality**
- KDE Plasma
- Steam + game-streaming server (Sunshine/Moonlight)
- Emulation suite (ryubing / Nintendo Switch via home-manager)
- Local AI inference server (`local_ai_server.nix`)
- Dedicated games disk mount, OBS Studio
- OpenLogi (`openlogi.nix`, NixOS + home-manager): agent as a `jrh` systemd
  user service; mouse Back/Forward switch virtual desktops; keeps the MX Keys
  on the Linux (PC) modifier layout. Config is seeded once, then GUI-managed
- SMB **client** (mounts `server` shares)
- SSH server, GnuPG agent, Tailscale

**Networking** — Tailscale client.

**Secrets** — none directly.

---

### `server` — headless media / automation / storage

Runs the self-hosted media stack, *arr automation, photo backup, file sharing,
and a Tailscale-fronted reverse proxy. Bulk and fast storage for the household.
Uses **stable** nixpkgs (`nixos-26.11`).

**Hardware**
- GPU: integrated, used for Jellyfin transcoding (`hardware.graphics.enable = true`)
- Storage: `tank` (bulk HDD ZFS), `fasttank` (SSD/NVMe ZFS); root per `hardware-configuration.nix`

**Composition**
- NixOS: see `hosts/server/default.nix` (zfs, smb_share_server, mullvad, nginx, media + arr stack, …)
- Home-manager (`users/jrh/home/server.nix`): `common.nix` only (headless)

**Functionality**

| Category | Service | Port / notes |
|---|---|---|
| Media | Jellyfin | `:8096`, LAN. Base URL `/jellyfin`, OIDC via `sso-auth` plugin (installed via Jellyfin plugin catalog). |
| Media | Navidrome | default, LAN. Reverse-proxied at `/navidrome/`. |
| Media | Immich | `:2283` bound loopback; reached via dedicated nginx HTTPS listener on `:2443` (Immich doesn't support subpath serving). Native OIDC configured in Immich admin UI. |
| Files | Nextcloud | `:80`, LAN. PostgreSQL + Redis, datadir `tank/personal/nextcloud`. Admin pw in `nextcloud-adminpass.age`. `user_oidc` app configured against Authelia; `allow_local_remote_servers=true` so PHP can reach the tailnet FQDN. |
| RSS | FreshRSS | Own nginx vhost on `127.0.0.1:8083`, reverse-proxied at `/freshrss/`. PostgreSQL via unix socket. SSO via HTTP-auth mode: nginx forwards Authelia's `Remote-User` to PHP-FPM as `REMOTE_USER`. See [docs/freshrss_recovery.md](./docs/freshrss_recovery.md) if locked out. |
| *arr | Radarr / Sonarr / Lidarr / Prowlarr / Jellyseerr / Flaresolverr | defaults, LAN. All *arr apps gated by Authelia forward-auth at nginx; each app's own auth set to "Disabled for Local Addresses". Jellyseerr keeps its own auth (no upstream subpath support — see `docs/TODO.md`). |
| Downloads | qBittorrent | `openFirewall = false`. Traffic kill-switched to `tailscale0` via nftables. Web UI `:8080`, **Tailscale-only**, behind Authelia forward-auth. |
| Reverse proxy | nginx | HTTPS via Tailscale cert (`server_name _` catch-all on `:443`, plus a dedicated `:2443` listener for Immich). `recommendedProxySettings = false`; per-location `proxyHeaders` / `autheliaSnippet` helpers in `nginx.nix` control `X-Forwarded-*` shaping (auth'd locations pin XFF to loopback so upstream "local address" auth-bypass works). |
| SSO / identity | Authelia | Loopback, reached at `/authelia/`. SQLite storage, LDAP backend to LLDAP, OIDC issuer with per-client PHC-hashed secrets. Runtime cookie-domain config assembled from `tailscale-hostname.age`. |
| SSO / identity | LLDAP | Loopback (`:3890` LDAP, `:17170` admin UI); admin reached via SSH port-forward for now. Base DN `dc=homelab,dc=local`. Two service accounts in `lldap_strict_readonly`: the admin bootstrap, and `authelia_bind` used by Authelia. |
| Monitoring | Prometheus | Loopback `:9090`, `--web.route-prefix=/prometheus`. Node + ZFS + systemd + nginx + Postgres exporters, all loopback. Reverse-proxied at `/prometheus/` behind Authelia. |
| Monitoring | Alertmanager | Loopback `:9093`, `--web.route-prefix=/alertmanager`. Routes to a local `alertmanager-ntfy` bridge, which publishes to ntfy `server-alerts`. Reverse-proxied at `/alertmanager/` behind Authelia. |
| Monitoring | Grafana | Loopback `:3000`, `serve_from_sub_path` under `/grafana`. Prometheus datasource + Node Exporter Full dashboard provisioned. OIDC via Authelia (env-injected endpoints); role-mapped via LLDAP `admins` group. Admin pw in `grafana-admin-password.age`. |
| Monitoring | Gatus | `:8084`. HTTP healthchecks against every service on loopback (bypasses nginx); alerts to ntfy `server-uptime`. |
| Monitoring | ntfy | `:8085`. Push notifications for alertmanager + gatus + notify-failure + zfs-health-check. |
| Dashboard | Homepage Dashboard | `:8082`, behind Authelia forward-auth at `/`. Tailnet domain from `tailscale-domain.age`. All widget backend calls hit `127.0.0.1` server-side so they bypass nginx and stay live behind SSO. |
| Other | ZFS, SMB server, Mullvad WireGuard (qBittorrent VPN), SSH, GnuPG | |

**Networking**
- Tailscale node, hostname registered in agenix
- LAN TCP: 22 (SSH), 80 (Nextcloud), 8096 (Jellyfin), Navidrome, arr defaults,
  8082 (Homepage), 8084 (Gatus), 8085 (ntfy), 5055 (Jellyseerr), SMB
- Tailscale-only TCP:
  - 443 (nginx catch-all — Homepage, Jellyfin, Navidrome, *arr, qBittorrent,
    Nextcloud, FreshRSS, Prometheus, Alertmanager, Grafana, Authelia portal)
  - 2443 (nginx TLS listener dedicated to Immich — no subpath support upstream)
- Loopback only: LLDAP (`:3890` LDAP, `:17170` admin UI), Prometheus, Alertmanager,
  Grafana, Immich backend, Authelia, exporters
- Mullvad WireGuard interface for qBittorrent

**Storage layout** — defined in `hosts/server/storage.nix` via
`boot.zfs.extraPools` and `systemd.tmpfiles.rules`. Native ZFS mountpoints —
do **not** add these datasets to `hardware-configuration.nix`.

`tank` (bulk):
- `tank/backups/{desktop,laptop,macbookpro}` — host backups
- `tank/media/{movies,tv,music,books,games}` — finished media
- `tank/media/torrents/*` — qBittorrent download dirs (per-arr ownership)
- `tank/media/usenet/*` — usenet incomplete + complete
- `tank/personal/{photos,documents,downloads,development}` — personal files
- `tank/personal/photos/immich` — immich backing store

`fasttank` (fast):
- `fasttank/containers` — docker data root

**Secrets (agenix)**

| Secret | Used by | Purpose |
|---|---|---|
| `tailscale-hostname.age` | `nginx.nix` / `authelia.nix` / `grafana.nix` / `nextcloud.nix` | Tailscale cert hostname; also referenced by Authelia's cookie-domain and OIDC redirect_uri templates (declared with an authelia-scoped name so its decrypted copy is readable by `authelia-main`) |
| `tailscale-domain.age` | `homepage-dashboard.nix` | Dashboard domain |
| `mullvad-wg-private-key.age` | `mullvad.nix` | WireGuard private key |
| `mullvad-wg-preshared-key.age` | `mullvad.nix` (commented) | WG preshared key |
| `nextcloud-adminpass.age` | `nextcloud.nix` | Nextcloud admin password |
| `freshrss-password.age` | `freshrss.nix` | FreshRSS default user password (break-glass; SSO uses HTTP auth) |
| `homepage-*.age` | `homepage-dashboard.nix` | Per-service widget API keys / creds |
| `grafana-admin-password.age` | `grafana.nix` | Grafana local admin password |
| `lldap-jwt-secret.age` / `lldap-key-seed.age` / `lldap-admin-password.age` | `lldap.nix` | JWT signing, DB encryption seed, admin bootstrap password |
| `authelia-jwt-secret.age` / `authelia-storage-encryption-key.age` | `authelia.nix` | Authelia identity-validation JWT + storage encryption |
| `authelia-oidc-hmac-secret.age` / `authelia-oidc-jwks-key.age` | `authelia.nix` | OIDC HMAC + RSA JWKS private key (do NOT rotate JWKS while tokens are in the wild) |
| `authelia-lldap-bind-password.age` | `authelia.nix` | Password for the `authelia_bind` LLDAP user |
| `authelia-oidc-client-<app>-hash.age` | `authelia.nix` | PHC-hashed client secret per OIDC app (grafana / immich / nextcloud / jellyfin). Plaintext is entered into each app's UI. |
| `grafana-oidc-client-secret.age` | `grafana.nix` | Plaintext OIDC secret for Grafana (env-injected into `GF_AUTH_GENERIC_OAUTH_CLIENT_SECRET`) |

---

### `admin` — homelab admin / hypervisor / PXE host

Headless management box on the homelab LAN: runs libvirt VMs bridged onto the
LAN, serves netboot.xyz for PXE installs, and holds the IaC tooling (OpenTofu,
Ansible) used to provision the rest of the lab. Uses **stable** nixpkgs (`nixos-26.11`).

VM definitions are **not** in this repo: they live in a separate OpenTofu repo
(planned CI/CD: plan on PR, apply on merge). This flake only provides the
hypervisor, bridge and tooling those VMs run on.

**Hardware**
- CPU: Intel (`kvm-intel`, microcode updates)
- Storage: ext4 root (`/dev/disk/by-label/root`), vfat ESP (`/dev/disk/by-label/boot`)
- Wired: `eno1`, enslaved to bridge `br0`

**Composition**
- NixOS: see `hosts/admin/default.nix` (`virtualization_host.nix`, `netbootxyz.nix`)
- Home-manager: `jrhassistant` only (`users/jrhassistant/home.nix`); no `jrh` account on this host

**Functionality**
- libvirt/QEMU hypervisor (swtpm, SPICE USB redirection, VMs not run as root);
  VMs attach to `br0` (or `virbr0`). VM images in `/var/lib/libvirt/vms`.
- netboot.xyz OCI container (state in `/var/lib/netbootxyz/{config,assets}`)
- IaC tooling: opentofu, ansible, ansible-lint, sshpass, jq, yq-go,
  cdrtools/xorriso (cloud-init ISOs)
- `jrhassistant` is the host's user (`username` specialArg) with a Rex server, but **not** in libvirtd/kvm: libvirt access is root-equivalent, so agents manage VMs only through merged config (applied by `nixos-upgrade`). Humans in libvirtd/kvm: `localadmin` here, and `jrh` on any host running libvirt.
- `localadmin` break-glass account kept from the original install (wheel, libvirtd, kvm); last resort only
- SSH server, Tailscale

**Networking** — systemd-networkd; `br0` on `eno1` with static `10.0.10.10/24`
(plus DHCP), gateway/DNS `10.0.10.1`, domain `homelab.internal`.
Open ports: TCP 22 (SSH), 16509 (libvirtd), 3000 (netboot.xyz UI),
8080 (netboot.xyz assets); UDP 69 (TFTP).

**Secrets** — none directly.

---

### `node1` / `node2` — bare homelab nodes

Two identical headless boxes, currently a minimal base (no services yet).
Uses **stable** nixpkgs (`nixos-26.11`).

**Hardware**
- CPU: Intel (`kvm-intel`, microcode updates)
- Storage: ext4 root (`/dev/disk/by-label/root`), vfat ESP (`/dev/disk/by-label/boot`)

**Composition**
- NixOS: see `hosts/node1/default.nix`, `hosts/node2/default.nix` (`common.nix`, `auto_upgrade.nix`, `openssh_server.nix`, `agenix.nix`)
- Home-manager: `jrhassistant` only (`users/jrhassistant/home.nix`); no `jrh` account on these hosts

**Functionality**
- `jrhassistant` is the host's user (`username` specialArg) with a Rex server; pull-based deploys from `main` via `nixos-upgrade`
- `localadmin` break-glass account kept from the original install (wheel); last resort only
- SSH server, Tailscale

**Networking** — NetworkManager, DHCP. Open ports: TCP 22 (SSH).

**Secrets** — none directly.
