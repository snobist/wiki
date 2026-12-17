# Access — services, auth routes, credential pointers

Where every credential lives and how each service is reached. **Pointers only — never values.**
`Last-verified: 2026-09-12` — most rows are imported from the 2026-08-31 Codex bundle (old Mac) and need
re-verification on the current Mac (`alexgrtsenko`). Status column says what is known.

| Service | Reach | Auth | Credential pointer | Status |
| --- | --- | --- | --- | --- |
| Wiki git remote (private) `github.com/snobist/wiki` | `bin/sync.sh`; LaunchAgent `com.alex.wiki-sync` every 15 min | SSH key `wiki-sync` | `~/.ssh/id_ed25519_wiki` (Host github.com in `~/.ssh/config`); `.secrets/git-remote` holds the URL | verified 2026-09-14; `/bin/bash` has Full Disk Access for the agent |
| Oracle Confluence | `confluence.oraclecorp.com` via Codex MCP `confluence` (`https://emcp.oracle.com/atlassian/centralconfluence/v2`, OAuth) or browser-authenticated Chrome fallback | OAuth / browser session | none stored; OAuth in Codex, session in Chrome | recovery cookbook: [[confluence-access]] |
| Oracle Jira | CLI wrappers `cli-ticket-create` / `cli-ticket-update` (Codex bundle `tools/bin`) | personal token | env `JIRA_URL`, `JIRA_PERSONAL_TOKEN`; fallback `~/.codex/config.toml` | token was excluded from bundle — re-create; see [[jira-workflow]] |
| Slack (Oracle workspace) | browser-derived auth script (Codex skill `slack-browser-access`) | `xoxc` token + `d`/`x` cookies decrypted from Chrome via Keychain | Keychain: browser "Safe Storage" item; script path in bundle | needs port to new Mac paths; see [[slack-access]] |
| Grafana / Loki (`oc1.octo.oraclecloud.com/grafana`) | `grafana-loki-query` wrapper | Chrome cookie `picauth_0` (Profile 2) via Keychain `Chrome Safe Storage` | Keychain item `Chrome Safe Storage` / account `Chrome` | old Mac paths; see [[grafana-access]] |
| OraHub (Oracle GitLab) — OFS repos | local checkouts `~/Documents/OFS_REPOS/*` | git creds | whatever git uses on the Mac (Keychain via osxkeychain helper) | unverified |
| Oracle Cloud console / CLI | `cloud.oracle.com/?tenant=grytsenkoa&region=eu-frankfurt-1`; instance `instance-20260318-1649` (A1.Flex 4 OCPU / 24 GB, AD-3). CLI: `oci session authenticate --region eu-frankfurt-1 --profile-name DEFAULT` (browser login, token lasts < 24 h; `~/.oci/config` says us-phoenix-1, so pass `--region eu-frankfurt-1 --auth security_token`) | Oracle account, browser SSO | none stored; session token under `~/.oci/sessions/DEFAULT` | console used 2026-11-28 to reboot the hung box via Alex's Chrome; CLI token was expired |
| OCI (stillcasting + MAS host) `130.61.219.74`, user `ubuntu` | `ssh -o ServerAliveInterval=15 -i <key> ubuntu@130.61.219.74` (from the Mac; Cowork VM cannot open SSH) | SSH key (1675 B, RSA PEM) | Backup: `~/Library/CloudStorage/OneDrive-OracleCorporation/private_folder/stillcasting/ssh-key-2026-03-18.key` (+ `INSTRUCTIONS.md` recovery notes, + `claude-export-2026-08-29/` with old wikis & transcript). File is OneDrive **cloud-only** — must be downloaded ("Always keep on this device") before use; `chmod 600`. Local working copy: `~/.ssh/oci-mas.key` (installed 2026-09-14 by `bin/stillcasting-diag.sh`) | SSH verified working from Claude Code 2026-09-14; see [[infra-deploys]] |
| stillcasting repo (private) `github.com/snobist/stillcasting.app` | `git@github.com:snobist/stillcasting.app.git`; local clone `~/Documents/Private_Projects/stillcasting` (branch `develop`) | SSH key `wiki-sync` (same `Host github.com` entry) | `~/.ssh/id_ed25519_wiki` | verified 2026-09-14; branches: main, develop, fix/import-cascade |
| financial-research-mas repo (private) `github.com/snobist/mas` | `git@github.com:snobist/mas.git`; local clone `~/Documents/Private_Projects/financial-research-mas` | SSH key `wiki-sync` (same `Host github.com` entry) | `~/.ssh/id_ed25519_wiki` | verified 2026-09-15; branches: main (live), develop, feature/*, design/* |
| Kasm Workspaces (OCI box) `https://stillcasting.app:8443` | browser login | `admin@kasm.local` password | `.secrets/kasm-admin` (chmod 600; reset 2026-11-04 via kasm_db, sha256(pw+salt)) | original install creds were never saved; `user@kasm.local` unchanged — reset from admin UI if needed |
| stillcasting.app prod | Docker on OCI box, Caddy/nginx, Postgres | SSH | as above | see [[stillcasting-index]] |
| Google Search Console + GA4 (stillcasting) | Domain property `sc-domain:stillcasting.app` (Restricted user) and the GA4 property (Viewer) via service account `stillcasting-readonly@my-trial-project-198215.iam.gserviceaccount.com` (GCP project `my-trial-project-198215`; Search Console API + Analytics Data API enabled) | service-account JSON key, scopes `webmasters.readonly` + `analytics.readonly` | `.secrets/gsc-ga4-service-account.json` (chmod 600) | verified 2026-09-24 (GSC query OK from the Mac with `google-auth`+`requests` under python3.9 `--user`); GA4 property id: see [[gsc-performance]] |
| IBKR | Client Portal API (planned for MAS) | IBKR login | not stored | see [[investing]] |
| OpenRouter, Telegram bot, Langfuse (MAS) | `.env` on the OCI box | API keys | `.env` in the MAS deploy dir on the box (never copied here) | see [[infra-deploys]] |
| Threads API (StillCasting Meta app `2369836840444549`, Threads app ID `2241408060085267`) | `graph.threads.net/v1.0` from the OCI box; app settings at developers.facebook.com (Alex's FB login, Chrome) | long-lived user token for Threads tester @snobist (id 40435045379477309); scopes basic, content_publish, manage_replies, manage_insights, read_replies, keyword_search (own posts only until App Review; re-issue via OAuth link + `python -m stillsocial.settoken`, redirect https://localhost/) | `THREADS_APP_ID`, `THREADS_APP_SECRET`, `THREADS_TOKEN` in `/home/ubuntu/stillcasting/.env` (600) | verified 2026-12-17; token expires ~2027-02-14 (refresh via `th_refresh_token`); 250 posts/24 h |
| Telegram bot @stillcasting_bot (Threads post approval; separate from MAS bot) | Bot API from the OCI box | bot token | `SOCIAL_TELEGRAM_TOKEN` in `/home/ubuntu/stillcasting/.env` | getMe ok 2026-12-09; Alex's chat id in `SOCIAL_TELEGRAM_CHAT_ID` (bot answers only that id) |
| Anthropic API (stillcasting social drafts) | `api.anthropic.com` from the OCI box | API key | `ANTHROPIC_API_KEY` in `/home/ubuntu/stillcasting/.env` | verified 2026-12-09 (models list) |
| Anthropic / Claude | Cowork desktop app, Claude Code | account | n/a | — |

## Rules for sessions
1. Look here before asking Alex "where is the key for X".
2. If a route is marked *unverified*, verify it once, then update the row and `Last-verified`.
3. A new service → add a row *before* finishing the task.
4. From a Cowork session the shell is a Linux VM: it can read files in mounted folders (`$HOME/mnt/Documents/…`)
   but **cannot** read macOS Keychain. For Keychain-backed routes use a macOS-side script (Codex / Terminal)
   or ask Alex to export into `.secrets/`.
