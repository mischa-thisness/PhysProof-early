> ✅ **RESOLVED 2026-08-01 — Forgejo was rehosted onto `legion-cachy`.** The "host TBD" question is answered. Found incidentally while deploying the EG4 monitoring stack (it owned port 3000, which is why Grafana there runs on 3001).
>
> - Runs **natively**, not in Docker: `/usr/bin/forgejo web -c /etc/forgejo/app.ini`, systemd unit `forgejo` (enabled + active).
> - Version **16.0.1+gitea-1.22.0**.
> - **Bound to loopback only**: `HTTP_ADDR = 127.0.0.1`, `HTTP_PORT = 3000`, `ROOT_URL = http://localhost:3000/`. Git SSH on **port 2222**, also loopback-only. So it is currently reachable *only from legion itself* — not over the LAN and **not over Tailscale**. To use it from the Mac you must either rebind it to the Tailscale IP or tunnel: `ssh -L 3000:127.0.0.1:3000 -L 2222:127.0.0.1:2222 legion-cachy`.
> - **`SSH_DOMAIN = forgejo`** — this is why the ~7 repo remotes still reading `git@forgejo:mischa/<repo>.git` were left that way. Restoring a `forgejo` SSH alias (→ legion-cachy, port 2222) plus reachability would revive them as-is.
> - Only **2 repos present** so far under `/var/lib/forgejo/data/gitea-repositories/mischa/`: `physproof.git`, `lean-quantuminfo.git`. The rest of the old CT126 repos have **not** been restored — the `git bundle` snapshots in `~/My Drive/git-backups/` are still the only copy of those.
>
> Everything below this line describes the **dead CT126 instance** and is historical only.

> **2026-06-10 interim backup**: until the new Forgejo host exists, all forgejo-only/remote-less repos were snapshotted as verified `git bundle`s in `~/My Drive/git-backups/` (Google Drive = off-machine): camera-intelligence, devolver-deploy, ha-puc, lifecap, panoptes, slate, homelab-healthcheck, Nitter, home-planning-repo, + vall-bunkhouse tarball (repo had zero commits). Bundles are point-in-time — re-bundle or push once the new host is set. `git.thisness.us` no longer resolves (was the SSH alias for CT 126; Nitter's remote still points there). The home-dir repo (`/Users/m/.git`) was RETIRED the same day: history bundled, `.git` moved to `~/.Trash/home-repo-dot-git-2026-06-10` — `~` is no longer a git repo.

# Forgejo Git Server (Zima Forge)

Last verified: 2026-02-24

## Infrastructure
- **Container**: CT 126, IP `192.168.8.126`
- **Web UI**: `https://zima-forgejo.thisness.us` (via Caddy on .121 + Cloudflare tunnel)
- **SSH**: `ssh://git@git.thisness.us/` (port 22, direct to .126 via AdGuard DNS rewrite)
- **HTTP API**: port 3000 on .126; Caddy reverse-proxies HTTPS
- **Database**: SQLite at `/var/lib/forgejo/forgejo.db`
- **Repos**: `/var/lib/forgejo/repositories`
- **Config**: `/etc/forgejo/app.ini`
- **Run user**: `git`

## Authentication
- **Web/API login**: user `mischa`, creds in 1Password "Forgejo" (OpenClaw vault)
- **API token**: 1Password "Forgejo API Token" (Personal vault), field `credential`
- **SSH key**: 1Password "Forgejo SSH Key" (Personal vault), ed25519
  - Fingerprint: `SHA256:rgi25XWhGep+1bid1SB9V8CB2HB9tWJSN5Gh+uDNic4`
  - Registered in Forgejo as "1Password - Claude Code" (ID 3)
  - Public key file: `~/.ssh/1p-keys/forgejo.pub` (for SSH config identity matching)

## Git Config (Windows Legion)
- `.gitconfig`: user `mischa <mischa@thisness.us>`, `core.sshCommand` = Windows OpenSSH
- `url.insteadOf`: HTTPS Forgejo URLs auto-rewrite to SSH (`ssh://git@git.thisness.us/`)
- HTTPS fallback: Git Credential Manager has stored API token for `zima-forgejo.thisness.us`
- SSH config: `Host git.thisness.us` with `IdentitiesOnly yes` pointing to `1p-keys/forgejo.pub`

## Git Config (Pixel/Termux)
- `.gitconfig`: same user/email, `url.insteadOf` rewrite, `credential.helper store`
- HTTPS fallback: `~/.git-credentials` has API token (no 1Password CLI on Pixel)
- SSH key: `~/.ssh/id_ed25519_forgejo` (generated 2026-02-16, registered as "pixel-termux")
  - Fingerprint: `SHA256:5BjgypWIYi8C//n2WxUUVzG5gtMGgfOEUqYYzQo1R9o`
- SSH config: `Host git.thisness.us` with `IdentitiesOnly yes`
- Pixel SSH reachable on LAN: `ssh -p 8022 u0_a363@192.168.8.180` (Tailscale IP may time out)

## DNS
- `git.thisness.us` → `192.168.8.126` (AdGuard DNS rewrite, added 2026-02-16)
  - Overrides the `*.thisness.us → .121` wildcard
  - Required because Forgejo SSH runs on CT 126, not on Caddy CT 121
  - **Pixel `dig` returned empty** for `git.thisness.us` — but SSH/git still worked (may resolve via different path)
- `zima-forgejo.thisness.us` → `.121` (wildcard, Caddy reverse-proxies to .126:3000)

## Repos (as of 2026-02-16)
- `mischa/agent-docs` - Agent documentation
- `mischa/hello-forgejo` - Test repo for workflow validation
- `mischa/panoptes` - macOS TUI security/performance audit tool
- `mischa/silverbullet` - SilverBullet notes backup

## Creating a New Repo
```powershell
# Via API
$token = op read "[REDACTED-OP-URI] API Token/credential"
$body = @{ name = "repo-name"; auto_init = $true; default_branch = "main" } | ConvertTo-Json
Invoke-RestMethod -Uri "https://zima-forgejo.thisness.us/api/v1/user/repos" -Method POST -Headers @{Authorization="token $token"; "Content-Type"="application/json"} -Body $body
```

## Cloning
```powershell
# HTTPS URL auto-rewrites to SSH via .gitconfig insteadOf
git clone https://zima-forgejo.thisness.us/mischa/repo-name.git
# Or directly via SSH
git clone ssh://git@git.thisness.us/mischa/repo-name.git
```
