# PhysProof Live Dashboard — Setup Guide

## Architecture

```
Your machine                          Cloudflare Edge (free tier)
───────────────                       ─────────────────────────
Claude Code session                   Worker (physproof-dash)
  → make end                            ├─ GET  /         → dashboard
  → push-dashboard.sh                  ├─ GET  /api/state → JSON state
    → curl POST ────────────────────►  ├─ POST /api/sync  → receive updates
                                        └─ KV store       → persist data
                                              │
                                              ▼
                                        Browser (anywhere)
                                        physproof-dash.YOUR.workers.dev
```

Auto-refreshes every 30 seconds. Free tier handles this easily.

## Step 1: Deploy the Worker (one-time, ~5 minutes)

```bash
# Install wrangler if you don't have it
npm install -g wrangler

# Login to Cloudflare
wrangler login

# Create the project directory (or use the one from the download)
cd physproof-dash

# Create KV namespace
npx wrangler kv namespace create PHYSPROOF
# Output: "id = abcd1234..."
# Copy that id into wrangler.toml

# Set your sync key (choose any random string)
npx wrangler secret put SYNC_KEY
# Enter a strong random string when prompted. Save it — you'll need it locally.

# Deploy
npx wrangler deploy

# Output: https://physproof-dash.YOUR-SUBDOMAIN.workers.dev
```

## Step 2: Configure your local project (one-time)

In your PhysProof project root, create `.env`:

```bash
PHYSPROOF_DASH_URL=https://physproof-dash.YOUR-SUBDOMAIN.workers.dev
PHYSPROOF_SYNC_KEY=the-same-key-you-entered-above
```

Copy `push-dashboard.sh` into your scripts directory:

```bash
cp /path/to/physproof-dash/scripts/push-dashboard.sh scripts/push-dashboard.sh
chmod +x scripts/push-dashboard.sh
```

Add `.env` to `.gitignore`:

```bash
echo ".env" >> .gitignore
```

## Step 3: Wire it into the session workflow

Add the push to your `end-session.sh` — append this line at the end,
just before the summary output:

```bash
# Push to live dashboard
bash scripts/push-dashboard.sh 2>/dev/null || true
```

Or update the Makefile `end` target:

```makefile
end:
	@bash scripts/end-session.sh "$(or $(MSG),session update)"
	@bash scripts/push-dashboard.sh 2>/dev/null || true
```

## Step 4: Use it

```bash
# After any session:
make end MSG="session 5: proved spectrum_real"
# → scans sorry's
# → commits
# → pushes to dashboard
# → dashboard updates within 30s for anyone watching

# Or push manually anytime:
./scripts/push-dashboard.sh
```

Open your dashboard URL in any browser. It auto-refreshes.

## What the dashboard shows

- **Stats bar**: open sorry's, proven, ready, blocked, stuck, build status
- **Phase progress**: per-phase completion bars (Foundations → Prize)
- **Progress chart**: sorry count over time (open vs proven)
- **Sorry table**: filterable list of all sorry's with status, difficulty, attempts
- **Session log**: recent Claude Code session summaries
- **Sync indicator**: when data was last pushed from your machine

## Custom domain (optional)

In Cloudflare dashboard → Workers → physproof-dash → Triggers → Custom Domains:
Add `physproof.yourdomain.com` (domain must be on Cloudflare DNS).

## Security

- The dashboard (GET /) is public — anyone with the URL can view progress
- The sync endpoint (POST /api/sync) requires the SYNC_KEY header
- No code or proof content is transmitted — only sorry metadata and stats
- To make the dashboard private, add Cloudflare Access (free for up to 50 users)

## Cost

Free. Cloudflare Workers free tier gives you:
- 100,000 requests/day (dashboard + API combined)
- 1GB KV storage
- 10ms CPU per request

A dashboard refreshing every 30s from one browser = ~2,880 requests/day. 
You'd need 35 simultaneous viewers to hit the limit.
