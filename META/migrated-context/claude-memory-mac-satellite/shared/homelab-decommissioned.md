---
name: homelab-decommissioned
description: "The Zima/Proxmox homelab and ALL its containers/services are retired (2026) — what's gone, what survives, where Forgejo went"
metadata: 
  node_type: memory
  type: project
  originSessionId: 9acbfd87-f11d-446c-9025-e7fa4c18691f
---

# Homelab DECOMMISSIONED (2026)

As of ~2026 (confirmed during the 2026-05-31 security audit, homelab Tailscale nodes had been offline ~47 days), the **entire Zima/Proxmox homelab is gone**. Do not try to SSH to Zima, `pct exec` containers, or reach `192.168.8.x` homelab hosts — none exist.

## Gone
- **Zima host** (`192.168.8.21`, Proxmox) and **every container**: Forgejo (CT126), MetaMCP (CT127), Matrix (CT125), SilverBullet (CT123), Hermes/CLIProxyAPI (CT135), the *arr media stack (101-109), Grafana/Loki/InfluxDB (201/202/205), OpenClaw agents (CT117/203/204), camera, nitter, caddy, garmin, etc.
- The `192.168.8.0/24` LAN and all homelab Tailscale nodes (zima, metamcp, slate, homeassistant…).
- AdGuard on the old Slate; the `git.thisness.us` AdGuard DNS-rewrite (so that hostname no longer resolves).

## Survives
- **Devices**: this Mac (`book`), Legion (`legion-cachy`, still on Tailscale `[REDACTED-TAILSCALE-IP]`), Pixel, Sonos Beam/TV.
- **Cloudflare account** + the **public web apps** — `thisness.us`, `physproof.thisness.us`, `gsd.physproof.thisness.us`, `img.thisness.us` — now hosted off-homelab (e.g. Cloudflare Pages/Workers). These returned HTTP 200 in the audit.
- **Stale to clean up**: Cloudflare Access apps + DNS records for the dead `zima-*` / `matrix` / `metamcp-auth` origins still exist (matrix → 530, others → Access 302 from the edge only).

## Git / Forgejo
- **Forgejo was rehosted off Zima** (still self-hosted) — **current host TBD** (provide it).
- ⚠️ The `forgejo` SSH alias (`~/.dotfiles-sync/ssh/config`) still points at dead `192.168.8.126` via `tailscale ssh root@zima`, and **7 repos under `~/projects` use `git@forgejo:`** — pushes there fail until the alias/remotes are repointed.
- Some repos use GitHub (`mrkd`, `agentchattr`).

## Tombstoned memory files (historical only)
`network-topology`, `security-config`, `ssh-keys`, `metamcp`, `metamcp-oauth-proxy`, `cloudflare`, `shares-syncthing`, `matrix-bots`, `forgejo`.
Still valid: [[audio-routing]], [[kimi-audio]] (Legion), [[pixel]], [[subagents]], [[planning-workflow]], [[security-audit]].
