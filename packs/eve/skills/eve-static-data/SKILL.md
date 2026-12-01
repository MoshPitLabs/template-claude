---
name: eve-static-data
description: Load before using EVE static data — types, groups, categories, market groups, dogma, solar systems, regions, stations, stargates, races and similar — from the Static Data Export (sde.evetech.net or the zip downloads), or before calling the remaining ESI /universe routes or the image server.
---

# EVE static data

Static data comes from the Static Data Export (SDE), not from crawling ESI (https://developers.eveonline.com/docs/services/static-data/, https://developers.eveonline.com/blog/the-sde-over-http-static-data-dynamically). At compatibility date 2026-11-19 ESI removed the static `/universe/*` routes (types, groups, categories, systems, constellations, regions, stations, stargates, stars, planets, moons, asteroid belts, races, bloodlines, ancestries, factions, graphics, schematics). Remaining `/universe` routes at that date: `POST /universe/ids`, `POST /universe/names`, `GET /universe/structures`, `GET /universe/structures/{structure_id}` (scope `esi-universe.read_structures.v1`), `GET /universe/system_jumps`, `GET /universe/system_kills`. `/dogma/*` and `/markets/groups` were still in the spec at 2026-11-19; check the spec at the pin before relying on them.

SDE API (`https://sde.evetech.net`; it does not go through Tranquility, so the daily downtime does not affect it):

- `https://sde.evetech.net/tranquility/latest/` redirects to the current release and lists its build number, release date and every table with links. Releases are listed newest first under `/tranquility/`.
- One record: `<table>/<key>.json` (for example `types/587.json`). Whole table: `<table>.jsonl` (JSON Lines) with `<table>.schema.json`, or `<table>.fb` with `<table>.fbs` (FlatBuffers). No YAML. Responses are gzip-compressed (`curl --compressed`).
- Records start with their key under a proper name (for example `typeID`; the JSON Schema names the key). Numbers are plain JSON numbers (`1.0` is written `1`; very large values such as moon `massDust` are floats). Required fields are always present, even when empty; optional fields are left out when they have no value.
- Releases follow data changes (about 10 minutes after a Tranquility deployment, and also outside deployments). Build numbers are not unique: tell releases apart by the `release` field. `latest/` redirects to the current release; each release has its own URL (`/tranquility/<release>/`), and the table URLs `latest/` returns point to that exact release, so use a release URL when a batch of requests must come from one release. Only the current and previous release are kept; older release URLs stop working.
- Stay current without re-downloading: each table's `version` changes only when its data changes, every resource supports `ETag` / `If-None-Match` (304 when unchanged), and each release has `_changes` (what changed since the previous release) and `_schemaChangelog` tables.

Zip downloads still exist for now (`https://developers.eveonline.com/static-data/tranquility/latest.jsonl` returns the current build; `eve-online-static-data-latest-jsonl.zip` and `-yaml.zip` redirect to the build's file). The 2025 SDE rework was not backwards compatible (no `bsd` or `universe` folders; schema changes in the schema changelog): code written against the old layout needs migration.

Rules:

- Pin the SDE release the code was tested against (`[sde]` in `.claude/local/eve.toml`); check `_schemaChangelog` before moving to a newer one.
- Load what the feature uses (single records or a few tables), cache it locally, and refresh by release, not by polling per request.
- Names for arbitrary IDs (characters, corporations, structures) come from `POST /universe/names` in batches; do not loop single-ID calls.
- The SDE omits most celestial names (stars, planets, moons, belts, NPC stations, stargates): build them from the solar system name and the rules in https://developers.eveonline.com/docs/guides/staticdata/ (Roman numerals for planets, localized words per language).
- An ID alone does not tell its entity type for every range: characters created before 2010-11-03 share ranges with corporations and alliances (https://developers.eveonline.com/docs/guides/id-ranges/). Resolve with `POST /universe/names`.
- Images come from the image server (https://developers.eveonline.com/docs/services/image-server/), not from ESI: `https://images.evetech.net/{category}/{id}/{variation}` with category `alliances`, `characters`, `corporations` or `types`; omit the variation to list the available ones (`logo`, `portrait`, and for types `icon`, `render`, `bp`, `bpc`, `relic` depending on the type). `size` takes powers of two from 32 to 1024; `tenant` defaults to `tranquility`. Images are PNG except character portraits (JPEG). Applications may point clients straight at the image server as a CDN; no local cache is needed. The Image Export Collection is deprecated.
