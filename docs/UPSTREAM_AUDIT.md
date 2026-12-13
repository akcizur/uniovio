# ONIO — upstream audit and import record

Audit date: 2026-12-13

## Import result

**Status: imported into `main`.**

- Target: https://github.com/akcizur/uniovio
- Upstream: https://github.com/iqui27/nuvio-native-legacy
- Upstream branch: `master`
- Audited upstream commit: `cfff24c5f7a6eab4e437e783c0547eec0dd99eef`
- Filtered upstream history head: `8c5cfcac99f6c2eda32cb542041e372282dbd0e0`
- ONIO import merge commit: `84e7ad7d4b480601577dfe1daba2e510d7de4b5c`
- Follow-up cleanup commit (one-off import workflow removed): `48d17e19966939cb765442b0677ebd9b904f6768`

The import preserved the upstream application tree and its source history, with one intentional history filter: upstream `.github/workflows/**` files were removed from the imported history. This was required because the available GitHub Actions token could not write workflow files without the separate `workflows` permission. ONIO's one-off import workflow was then deleted after the import completed.

The source commit IDs in the filtered graph differ from upstream because `git-filter-repo` rewrote history. For future upstream synchronization, apply the same filter to upstream before merging; a direct merge of unfiltered `upstream/master` will not have matching ancestry.

The imported tree was recursively verified on GitHub:
- Recursive tree response was not truncated.
- 5,714 files were present at the post-import verification point (including the one-time import workflow, subsequently deleted).
- Key sources were present: `src/`, `tools/tpk.sh`, `tizen-tpk/NuvioTpk40/`, tests, assets, docs, and root `LICENSE`.
- Only the one-time ONIO import workflow remained under `.github/workflows/` before its removal.

## Backups

Two recovery refs were created before changing `main`:

- `onio/pre-import-main-20261213` — first pre-import state.
- `onio/pre-import-main-20261213-v2` — state immediately before the successful filtered import.

The audit/preparation branch is also available:

- `onio/import-prep` — contains the earlier import notes and PowerShell helper.

## License review

GitHub reports SPDX `GPL-3.0`; the upstream root `LICENSE` is the GNU General Public License, version 3 (29 June 2007).

A private clone, modification and fork are permitted. When distributing ONIO or modified binaries, preserve applicable copyright and license notices, provide GPLv3, mark material changes and their dates, license the covered combined work under GPLv3, and provide corresponding source under GPLv3 terms. For binaries, assess the corresponding-source and installation-information requirements for the actual distribution method and target device.

Additional bundled notices identified during the first pass:
- `src/pluginsjs/LICENSE-crypto-js`: MIT notice for CryptoJS.
- `deploy/app/art/icones/lucide/LICENSE`: ISC notice and MIT notice for icons derived from Feather.

This is a repository-level first pass, not a complete third-party SBOM or legal opinion. Before publishing ONIO binaries, inventory all bundled libraries, generated assets, fonts, codecs and platform SDK components and retain each applicable notice.

## Architecture and Samsung target

This is a native C application using SDL2 and GLES2. The Samsung native package is a Tizen package (`.tpk`), not the HTML/CSS/JavaScript client.

The build script `tools/tpk.sh` documents a dedicated `NuvioTpk40` build for Tizen 4/5 (2018–2020). It uses a special ARM shared-library build for Tizen 4/5 due to loader restrictions: no compiler TLS segment/relocations and a required ELF hash table. This is the correct build family for Samsung UE50RU7092 (2019, Tizen 5.0). Tizen 6+ packages are separate and must not be used for this TV.

The upstream README reports native Tizen 4/5 support and directs users to sign the unsigned package for their TV using Apps2Samsung. ONIO has not yet been built, signed or tested on the physical TV.

## Existing IPTV implementation

Do not build a parallel web-style IPTV module before reusing the native implementation:

- `src/iptvfontes.*`: per-profile IPTV source/account registry for Xtream, M3U and Stalker.
- `src/m3u.*` and `src/m3u_parse.c`: M3U playlist configuration, channel parsing, URL resolution, headers and channel metadata. Parser recognizes `tvg-id`, `tvg-logo`, `group-title`, `url-tvg`, `x-tvg-url` and related attributes.
- `src/epg.*`, `src/xmltv.*`, `src/guia.*`: XMLTV/EPG and guide pipeline.
- `src/aovivo.*`, `src/livecat.*`, `src/ltv.*`, `src/player.*`: live TV, channel/guide integration and native playback.
- `src/dados.*`: native persistent user-data directory probing and file persistence. Emscripten/WASM separately mounts IDBFS/IndexedDB. Native TPK does not use IndexedDB.
- M3U channel data has a 3,600-second in-memory/disk cache path in `src/m3u.c`. EPG has its own lifecycle/cache rules.

The planned Czech playlist and XMLTV URLs should be evaluated as configuration inputs to the existing native M3U/EPG pipeline after the ONIO rebrand.

## Known product constraints and remaining audit

- The README explicitly says JavaScript scraper plugins from Nuvio are not supported by this client; Stremio addons are supported. Do not claim compatibility with the Nuvio JavaScript plugin API without verifying a runtime/API implementation.
- The upstream project is explicitly unofficial and says it is not affiliated with NuvioMedia.
- Tizen 4/5 build requirements are specialized. Do not build `NuvioTpk60`, `NuvioTpk65` or the generic newer TPK for the target TV.
- The source still contains upstream Nuvio product identity. In particular:
  - `src/app_id.h` defines `NV_APP_ID_PRODUCTION` as `space.nuvio.native.legacy`.
  - `tizen-tpk/NuvioTpk40/tizen-manifest.xml` identifies the package/app as `NuvioTV002.Nuvio` and labels it `Nuvio Legacy`.
  - `deploy/app/appinfo.json` still has the webOS identity `space.nuvio.native.legacy`.
  - `src/atualizacao.c` references the upstream release API/page.
  - Artwork and update helpers include upstream URLs.
- These identities and endpoints must be changed before packaging ONIO. Package ID, application ID, user-data namespace and updater repository must be treated as separate values and made consistent across the native runtime and TPK host.
- The app currently supports the native TPK40 path for the intended TV; no ONIO build has yet been run.

## Next implementation phase

1. Create a dedicated ONIO rebrand branch from the imported `main`.
2. Introduce a single documented ONIO application identity for the TPK40 host and C runtime; ensure ONIO can coexist with upstream Nuvio and does not share its local data.
3. Rebrand visible title, icons, splash artwork and legal notices while retaining upstream copyright.
4. Point updater/release metadata at the ONIO repository and prevent accidental loading of upstream Nuvio binaries.
5. Build only `NuvioTpk40` for the first Samsung validation cycle (rename the package output/host identity to ONIO).
6. Run static tests/build gates, sign with the user's own Samsung certificate, then validate on the actual TV.
7. Validate the existing Czech M3U and XMLTV sources against the native IPTV pipeline.


## ONIO identity pass — 2026-12-13

The first rebrand implementation is tracked on branch `onio/rebrand`.
It establishes separate identifiers and update/data namespaces:

- C runtime ID: `space.onio.native`.
- Tizen native package/application: `ONIOTV0001` / `ONIOTV0001.ONIO`.
- Tizen display label: `ONIO`.
- Native user-data directory: `.onio`; explicit override: `ONIO_DATA_DIR`.
- Release API/page: `akcizur/uniovio`.
- Initial version baseline: `0.1.0`.
- TPK40 package output prefix: `ONIO-`.

The appinfo and Tizen widget versions were aligned at `0.1.0`. The test fixtures for
native data persistence and runtime identity were updated to match the new namespace.
A release preparation helper copies the TPK40 package and native library into
`build/onio-release/`; it gives the library the `-tpk40-arm.so` suffix required
by the updater's exact asset matcher.

This pass is **not a complete visual rebrand**. The inherited artwork, banners,
some internal target names and potentially other user-visible Nuvio strings still
need a systematic review. The internal `NuvioTpk40` directory and assembly name
are intentionally retained as implementation/build identifiers; the installed
Tizen package ID and label are ONIO.

No build or automated test suite has been executed in this environment. No TPK
has been signed or tested on a physical Samsung TV. These remain explicit gates
before calling ONIO installable or release-ready.


## ONIO brand and external-channel pass — 2026-12-13

The first visible-copy pass now uses ONIO for the updater's application title,
restart/install messages, the Linux preview window and Tizen host launch errors.
The embedded source-style and badge-pack labels now identify the ONIO defaults.

The inherited upstream Patreon, Ko-fi and Discord destinations are deliberately
empty in `src/apoio.h`. The app's support panel explains that the original
Nuvio channels are not ONIO channels; the legacy What's New support page is
skipped when no official ONIO destination is configured. This avoids routing
users to upstream fundraising/community channels from an independently branded
application. Add ONIO-owned destinations only after the project owner confirms
those URLs.

Compatibility references to the Nuvio account, web account, catalog and plugin
repositories remain where they identify the upstream service/API that ONIO
continues to consume. Internal ABI names such as `libnuvio.so`, `nv_tpk_*`,
`NuvioTpk40`, and the inherited diagnostic environment variables are not
user-facing brand strings and are intentionally retained in this pass.

This is a targeted copy and link pass, not a complete localization, accessibility
or binary-artwork audit. No build, test suite, signing or device installation
was executed as part of this source-only update.


## Legal notice, onboarding and notice-feed pass — 2026-12-13

The legal screen now describes ONIO as an independent media-player fork and
states that it is not affiliated with NuvioMedia, the upstream maintainers,
Stremio, streaming/debrid services or TV manufacturers. The crash notifications
and native webOS device descriptor use ONIO as the client name; references to
the Nuvio account/authentication backend remain explicit because that service
is still consumed by this fork.

The inherited upstream owner-announcement feed at
`iqui27/nuvio-native-legacy/master/avisos.json` is disabled by default. The
optional compile-time `AV_CANAL_HOST` override remains available for an
ONIO-maintained or developer-preview feed. This avoids displaying announcements
from the upstream maintainer as if they were issued by ONIO.

The legacy onboarding guide and update-tour pages now identify ONIO, use the
build's `NV_VERSAO` value for the displayed app version, and are titled
“Novidades do ONIO”. Their old support page is skipped unless an ONIO-owned
support destination is configured. This remains a source-only branding pass;
no app build, test suite, signing or hardware test has run.
