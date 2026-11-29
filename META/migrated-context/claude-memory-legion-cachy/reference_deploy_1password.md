---
name: deploy-credentials-unattended-first-1password-is-last-resort
description: "Deploy creds resolve from ~/.config/physproof/deploy.env (0600) first; scoped CF token, no 1Password needed. Vault item + heredoc gotcha kept as fallback reference."
metadata: 
  node_type: memory
  type: reference
  originSessionId: de63909f-8d93-4548-b25b-e721c0e94819
  modified: 2026-08-12T13:30:59.175Z
---

`scripts/deploy-dashboard.sh` resolves Cloudflare credentials in **four
layers, the first three non-interactive** (rebuilt s820, 2026-08-12):

1. env var (`CF_API_TOKEN`, or deprecated `CF_API_KEY`) — shell or `.env`
2. **credentials file** — `$PHYSPROOF_CRED_FILE`, default
   `~/.config/physproof/deploy.env`, mode 0600 ← **the durable one**
3. system keyring via `secret-tool`
4. 1Password `op` CLI — **interactive, last resort**

**Why layer 2 exists.** The keyring was the only non-interactive source and
it is *not* session-independent: `secret-tool` needs a live keyring daemon on
`DBUS_SESSION_BUS_ADDRESS` plus an unlocked wallet. Cron, systemd units,
detached loops started before desktop login, and post-reboot deploys all fell
through to `op` and hung on a prompt nobody was there to answer. A 0600 file
has no daemon/bus/session/vault dependency and works inside agent worktrees,
which carry no `.env` (gitignored). Verified s820: a full production deploy
succeeded with `op` reporting "account is not signed in" and D-Bus unset.

**The file holds a SCOPED token only** — `physproof-deploy-unattended (s820)`,
id `[REDACTED-CF-ID]`, permissions Workers Scripts:Write +
Workers KV Storage:Write on account `[REDACTED-CF-ID]`, no
expiry. It cannot touch DNS, tunnels or billing. It also carries
`CF_ANALYTICS_TOKEN` and `PHYSPROOF_SYNC_KEY` (the latter for `push-*.sh`
inside worktrees).

**The Global API Key is deliberately never written to disk** — non-scopable,
full account control. Keyring + 1Password only.

**1Password fallback (only if the file AND keyring are both gone):**
- vault **OpenClaw** (NOT "Private"), item `[REDACTED-1PASSWORD-ITEM-ID]` ("Cloudflare")
- `op item get [REDACTED-1PASSWORD-ITEM-ID] --fields label="Deploy API Token" --reveal`
- also `label="Global API Key"`, `label="Analytics API Token"`
- a successful `op` fetch now auto-caches to **both** keyring and file
- the older `physproof-deploy-scoped (audit 2026-06-10)` token still exists on
  the account and in the vault; left untouched, not revoked
- every `op` call is `timeout -s KILL`-bounded — on a locked vault `op` blocks
  indefinitely rather than failing (this once hung a deploy 32 min)

**Other constants:** account `[REDACTED-CF-ID]`, KV namespace
`[REDACTED-CF-ID]`, worker `physproof-dash`, email
`cloudflare+mischa@thisness.us`.

**Heredoc quoting gotcha (fixed 2026-04-08):** inside `${VAR:+...}` in a bash
heredoc, double quotes are consumed by the shell, not passed through. The
metadata JSON needs `\"` inside the expansion or Cloudflare returns error
10021; manifests as `curl` exit 22 with `set -e` killing the script before the
error handler runs. Test with `cat <<HEREDOC | python3 -m json.tool`.

**How to apply:** never assume a deploy needs 1Password. If one prompts, the
cred file is missing or stale — restore it rather than signing in. Related:
[[feedback_auto_deploy_on_smoke]], [[feedback_deploy_vs_push]].
