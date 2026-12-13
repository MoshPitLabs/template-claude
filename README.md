# template-claude

A layered **Claude Code** agent team for repositories: a domain-free core (`team-lead`, `staff-engineer`, `senior-engineer`, `scout`, plus the specialists `security-engineer`, `sdet`, `project-manager`, `ux-designer`, `distinguished-engineer`) plus optional packs that add domain knowledge, tracker integration, hooks and permissions. A sync script renders core + packs and installs the result into your repositories.

- `core/` — agents, always-loaded team rules (roles, handoff brief, tiers, gates, extension points), `role-guard` and `verify-gate` hooks.
- `packs/arma/` — Arma Reforger (Enfusion) mod development: engine rules, W1–W4 gates, 18 skills, enfusion-mcp permissions and Workbench guard hooks.
- `packs/hytale/` — Hytale plugin and content development: server-pin and verification rules, 7 knowledge skills (API lookups, ECS/stats, assets/UI, persistence, worldgen, dungeons, compatibility), `/hytale-dev`, `/hytale-review`, `/hytale-release-check`, `/hytale-handoff`.
- `packs/wow/` — World of Warcraft addon development: flavor and build pin, taint and SavedVariables rules, 9 knowledge skills (API lookups, TOC and loading, frames/UI, secure code and taint, SavedVariables, events and performance, addon comms, libraries and packaging, compatibility), `/wow-dev`, `/wow-review`, `/wow-release-check`, `/wow-handoff`.
- `packs/twitch/` — Twitch Extension development (panel, overlay, component and mobile views, and the EBS): console pin without secrets, JWT, secret, CSP and review rules, 8 knowledge skills (API lookups with a dev.twitch.tv source map, Extension Helper, auth/JWT/EBS, Configuration Service, PubSub and chat, Bits, review and release, compatibility), `/twitch-dev`, `/twitch-review`, `/twitch-release-check`, `/twitch-handoff`.
- `packs/eve/` — EVE Online ESI and SSO application development: compatibility-date and scope pin, SSO and token-safety rules, rate-limit, error-limit and cache rules, 7 knowledge skills (API lookups, SSO auth, scopes, rate limits and caching, compatibility and versioning, static data, market and bulk), `/eve-dev`, `/eve-review`, `/eve-release-check`, `/eve-handoff`.
- `packs/usage/` — `/usage-report` (Claude Code cost, tokens, prompts and agent time by project, at API list prices) and `/context-report` (what fills the current session's context window); both render inline in T3 with a shared look.
- `packs/linear/` — Linear issue tracking (only `team-lead` writes; `/linear-start`, `/linear-file`).
- `sync-claude-config.sh` — installs the layers into target repositories, merging `settings.json` and `.mcp.json`, and never touching repository-owned files.
- `legacy/td-team/` — the previous `td`-based eight-agent setup, archived.

Requirements: `bash`, `jq`, `git`. Verification gates require Python 3 on Linux/WSL. Linear pack: the `mcp-servers` Claude Code plugin. Arma pack: the enfusion-mcp server (WSL build) and Arma Reforger Tools with Workbench. Hytale pack: JDK 25 (`javap`), `unzip`, and a repository-provided `scripts/verify.py`. WoW pack: `luacheck` (optionally `busted`) and a local clone of `Gethe/wow-ui-source`. Twitch pack: Node.js tooling the repository defines (lint, test, build) and a Twitch developer console account for the user. EVE pack: an application registered at developers.eveonline.com and the repository's own lint and test commands.

```bash
./sync-claude-config.sh                    # interactive: asks for packs, directory and repositories
./sync-claude-config.sh --dry-run ~/Code/<org> <repo>
./sync-claude-config.sh ~/Code/<org> <repo>
./sync-claude-config.sh --pack arma --pack linear <dir> <mod>   # Arma Reforger mod repository
./sync-claude-config.sh --pack hytale --pack linear <dir> <repo>  # Hytale plugin repository
./sync-claude-config.sh --pack wow --pack linear <dir> <addon>    # World of Warcraft addon repository
./sync-claude-config.sh --pack twitch --pack linear <dir> <repo>  # Twitch Extension repository
./sync-claude-config.sh --pack eve --pack linear <dir> <repo>     # EVE Online ESI application repository
./sync-claude-config.sh --render /tmp/team-render   # inspect the install
```

See `CLAUDE.md` for the layout and how to extend it, and `GENERALIZED-TEAM.md` for the design.

## Optional frontend pack

Run `./sync-claude-config.sh --pack frontend ~/Code my-app` and include any other desired packs in the same command. Invoke `/frontend-design` directly or let the team use it for new interfaces and redesigns.

The pack vendors [Anthropic’s frontend-design skill](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/frontend-design) unchanged with its Apache 2.0 license. To update, replace both files in `packs/frontend/skills/frontend-design/` from the same upstream revision and update the link. Team guidance lives separately in `packs/frontend/rules/frontend.md`.
