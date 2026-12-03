# erikriggenbach.com

Personal landing page. Static HTML/CSS served by Caddy on the shared DigitalOcean droplet (the one that runs stillinbook.com).

**Read `ssh sites-droplet cat /srv/HOSTING.md` before deploying.** The chess app comes first.

## Layout

| Path | What |
|---|---|
| `public/` | The site, copied as-is to `/srv/erikriggenbach/public/` |
| `deploy/erikriggenbach.caddy` | Caddy config, copied to `/etc/caddy/sites/erikriggenbach.caddy` |
| `scripts/deploy.sh` | rsync the site; `--caddy` also pushes the config, validates and reloads |

Preview locally: `python3 -m http.server -d public 8000`.

## First deploy

1. At Porkbun, point `erikriggenbach.com` and `www` at `147.182.184.3` (A records; remove the parking ALIAS/CNAME records).
2. Wait for `dig +short erikriggenbach.com` to return `147.182.184.3`.
3. `scripts/deploy.sh --caddy`. Caddy fetches the HTTPS certificate itself.

After that, `scripts/deploy.sh` for content changes.

## Private section (not set up yet)

Plan: `/private/*` behind Caddy `basic_auth`, served from `/srv/erikriggenbach/private/` — a directory separate from `public/`, so private pages can never leak through the public rsync. No server app needed, which keeps the droplet's memory free.

To turn it on:

1. On your Mac: `caddy hash-password` (or on the droplet: `caddy hash-password` as `sites`).
2. On the droplet, create `/srv/erikriggenbach/auth/users.caddy` (keep it out of git):
   ```
   basic_auth {
   	erik <hash>
   }
   ```
3. Uncomment the `handle_path /private/*` block in `deploy/erikriggenbach.caddy`, add a `private/` dir here plus an rsync line for it in `deploy.sh`, then `scripts/deploy.sh --caddy`.

If it later needs real logins (multiple users, sessions, per-page access), that means a small server app, which needs a memory cap and a sign-off per HOSTING.md.
