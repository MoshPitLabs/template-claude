---
name: eve-static-data
description: Load before using EVE static data — types, groups, categories, market groups, dogma, solar systems, regions, stations, stargates, races and similar — from the Static Data Export (sde.evetech.net or the zip downloads), or before calling the remaining ESI /universe routes or the image server.
---

# EVE static data

Static data comes from the Static Data Export (SDE), not from crawling ESI (https://developers.eveonline.com/docs/services/static-data/, https://developers.eveonline.com/blog/the-sde-over-http-static-data-dynamically). At compatibility date 2026-11-19 ESI removed the static `/universe/*` routes (types, groups, categories, systems, constellations, regions, stations, stargates, stars, planets, moons, asteroid belts, races, bloodlines, ancestries, factions, graphics, schematics). Remaining `/universe` routes at that date: `POST /universe/ids`, `POST /universe/names`, `GET /universe/structures`, `GET /universe/structures/{structure_id}` (scope `esi-universe.read_structures.v1`), `GET /universe/system_jumps`, `GET /universe/system_kills`. `/dogma/*` and `/markets/groups` were still in the spec at 2026-11-19; check the spec at the pin before relying on them.

SDE API (`https://sde.evetech.net`, served outside Tranquility):

- `https://sde.evetech.net/tranquility/latest/` redirects to the current release and lists its build number, release date and every table with links. Releases are listed newest first under `/tranquility/`.
- One record: `<table>/<key>.json` (for example `types/587.json`). Whole table: `<table>.jsonl` (JSON Lines) with `<table>.schema.json`, or `<table>.fb` with `<table>.fbs` (FlatBuffers). No YAML. Responses are gzip-compressed (`curl --compressed`).
- Releases follow data changes (about 10 minutes after a Tranquility deployment, sometimes more often). Build numbers are not unique per release: key caches on the release identifier. Only the current and previous release are kept. Each release has `_changes` and `_schemaChangelog` tables, and tables carry a `version` for change detection.

Zip downloads still exist for now (`https://developers.eveonline.com/static-data/tranquility/latest.jsonl` returns the current build; `eve-online-static-data-latest-jsonl.zip` and `-yaml.zip` redirect to the build's file). The 2025 SDE rework was not backwards compatible (no `bsd` or `universe` folders; schema changes in the schema changelog): code written against the old layout needs migration.

Rules:

- Pin the SDE release the code was tested against (`[sde]` in `.claude/local/eve.toml`); check `_schemaChangelog` before moving to a newer one.
- Load what the feature uses (single records or a few tables), cache it locally, and refresh by release, not by polling per request.
- Names for arbitrary IDs (characters, corporations, structures) come from `POST /universe/names` in batches; do not loop single-ID calls.
- Images (type icons, renders, portraits, logos) come from the image server (https://developers.eveonline.com/docs/services/image-server/), not from ESI.
