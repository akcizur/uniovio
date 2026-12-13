# ONIO — upstream audit and import preparation

Audit date: 2026-12-13

## Selected upstream

- Repository: https://github.com/iqui27/nuvio-native-legacy
- Branch: `master`
- Audited commit: `cfff24c5f7a6eab4e437e783c0547eec0dd99eef`
- Latest published release observed: `v2.0.8` (2026-10-21)
- Repository metadata: public, not archived, language C, default branch `master`.
- Recursive Git tree at the audited commit: 5,715 files / 5,957 tree entries.

The branch head was read directly from GitHub. The latest commit returned for that ref is dated 2026-12-06. The repository metadata showed a later push timestamp, but that does not itself prove a newer master commit.

## License review

GitHub reports SPDX `GPL-3.0`; the root `LICENSE` file contains the GNU General Public License, version 3 (29 June 2007).

A private clone, modification and fork are permitted. When distributing ONIO or modified binaries, preserve the applicable copyright and license notices, provide the GPLv3 license, mark material changes and their dates, license the covered combined work under GPLv3, and provide the corresponding source under GPLv3 terms. For binaries, the corresponding-source and installation-information requirements must be assessed for the actual distribution method and target device.

Additional bundled notices found during this pass:
- `src/pluginsjs/LICENSE-crypto-js`: MIT notice for CryptoJS.
- `deploy/app/art/icones/lucide/LICENSE`: ISC notice and MIT notice for icons derived from Feather.

This is a repository-level first pass, not a complete third-party SBOM or legal opinion. Before publishing ONIO binaries, inventory all bundled libraries, generated assets, fonts, codecs and platform SDK components and retain each upstream notice.

## Architecture and Samsung target

This is a native C application using SDL2 and GLES2. The Samsung native package is a Tizen package (.tpk); it is not the HTML/CSS/JavaScript web client.

The build script `tools/tpk.sh` documents a dedicated `NuvioTpk40` build for Tizen 4/5 (2018–2020). It uses a special ARM shared-library build for Tizen 4/5 because of loader restrictions: no compiler TLS segment/relocations and a required ELF hash table. This is the correct build family for the Samsung UE50RU7092 (2019, Tizen 5.0). The Tizen 6+ packages are separate and must not be used for this TV.

The upstream README reports Tizen 4/5 native support and directs users to sign the unsigned package for their TV using Apps2Samsung. The upstream release asset for v2.0.8 includes `Nuvio-2.0.8-NuvioTpk40.tpk`; it is an upstream test/install reference, not an ONIO-branded build.

## Existing features relevant to ONIO

The selected source already contains native IPTV components. Do not create a parallel web-style IPTV module before understanding and reusing these:

- `src/iptvfontes.*`: per-profile IPTV source/account registry; Xtream, M3U and Stalker types.
- `src/m3u.*` and `src/m3u_parse.c`: M3U playlist configuration, channel parsing, URL resolution, headers and channel metadata. Parser recognizes `tvg-id`, `tvg-logo`, `group-title`, `url-tvg`, `x-tvg-url` and related attributes.
- `src/epg.*`, `src/xmltv.*`, `src/guia.*`: EPG/XMLTV and guide pipeline.
- `src/aovivo.*`, `src/livecat.*`, `src/ltv.*`, `src/player.*`: live TV, channel/guide integration and playback path.
- `src/dados.*`: native persistent user-data directory probing and atomic file persistence. For Emscripten/WASM, `src/dados.c` separately mounts IDBFS/IndexedDB. Therefore native TPK storage is not IndexedDB.
- M3U channel data has a 3,600-second in-memory/disk cache path in `src/m3u.c`. EPG has its own cache lifecycle; it is not necessarily the same TTL.

The original requested Czech playlist and XMLTV URL should be evaluated as configuration inputs to the existing native M3U/EPG pipeline after import. A new IndexedDB schema is not appropriate for the native TPK.

## Known product constraints

- The README explicitly says JavaScript scraper plugins from Nuvio are not supported by this client; Stremio addons are supported. The presence of JavaScript-related source files does not establish full compatibility with Nuvio's web-plugin API. Verify the actual runtime/API before claiming compatibility.
- The upstream project is explicitly unofficial and says it is not affiliated with NuvioMedia.
- Tizen 4/5 build requirements are specialized. Do not build `NuvioTpk60`, `NuvioTpk65` or the generic newer TPK for this TV.
- The upstream package ID, signing flow, update mechanism, release URLs and service endpoints must be reviewed before ONIO distribution. ONIO must not accidentally overwrite or impersonate the upstream app.

## Import target state

Target: https://github.com/akcizur/uniovio

At audit time:
- Default branch: `main`
- Main commit: `99a8e30237bec7217cf50c3aacd217dea3dc9c04`
- Root tree contains only `README.md`.
- Repository is public and the connected GitHub account has admin/push permission.

The import helper in `scripts/import-upstream.ps1` is deliberately guarded. It will:
1. Clone the upstream repository and retain it as remote `upstream`.
2. Add `akcizur/uniovio` as remote `origin`.
3. Verify that target `main` is still the exact audited one-file initialization commit.
4. Push a backup branch before replacing target `main`.
5. Push upstream `master` to target `main` using an exact force-with-lease SHA.
6. Set local `main` to track the target remote.

If the target branch changes or contains additional files, the script aborts rather than overwriting unknown work.

## Not yet completed

No upstream source files have been imported into `main` by this audit. No application code has been modified, built, signed or tested on the physical TV. The import helper is prepared on branch `onio/import-prep`; run it locally after reviewing this report.
