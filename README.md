# ONIO

**ONIO** is an independent native TV media application derived from
[iqui27/nuvio-native-legacy](https://github.com/iqui27/nuvio-native-legacy).
It is a separate fork and is not affiliated with NuvioMedia or the upstream
maintainers.

The first target is **Samsung UE50RU7092 (2019), Tizen 5.0**. ONIO uses the
upstream native C / SDL2 / OpenGL ES client and its dedicated Tizen 4/5 host
(`NuvioTpk40` internally). The build artifact is branded `ONIO`.

## Current status

- [x] Upstream source imported into this repository.
- [x] GPL-3.0 license retained.
- [x] Dedicated ONIO Tizen package and runtime identifiers.
- [x] Separate ONIO local data directory (`.onio`).
- [x] Release checks redirected to this repository.
- [x] Tizen 4/5 package output renamed to `ONIO-...`.
- [ ] First reproducible TPK40 build.
- [ ] Sign with the owner's Samsung certificate.
- [ ] Install and test on the physical UE50RU7092.
- [ ] Replace inherited Nuvio artwork and remaining visible product branding.

**No ONIO binary has been built, signed or validated on a TV yet.**

## Target build — Samsung Tizen 4.0–5.5

The target device uses the native `.tpk` package, not the WebAssembly `.wgt`.
Tizen 5.0 belongs to the dedicated TPK40 build family.

On a Linux environment with Docker/compatible container runtime, the upstream
ARM build dependencies, and the required Tizen/.NET packaging SDK available:

```bash
NV_TPK_PACOTES=NuvioTpk40 bash tools/tpk.sh
```

The expected package is:

```text
build/tpk/ONIO-0.1.0-NuvioTpk40.tpk
```

The internal project folder and build target remain named `NuvioTpk40` for
compatibility with the imported host project. The installed Tizen application
identity is ONIO:

- Package ID: `ONIOTV0001`
- Application ID: `ONIOTV0001.ONIO`
- Display name: `ONIO`

The generated package is unsigned. Sign it locally for the target TV using
[Apps2Samsung](https://github.com/Apps2Samsung/Apps2Samsung) and the TV's DUID.
Do not install an unsigned package directly.

## Native functionality

ONIO inherits the native implementation from the upstream project, including
the media player and the existing IPTV pipeline:

- M3U/M3U8 playlist parsing and channel metadata.
- Xtream, M3U and Stalker source types.
- XMLTV / EPG guide data.
- Native playback through the existing TV player integration.
- Per-profile local data and settings.

The native client supports Stremio addons. Compatibility with Nuvio's
JavaScript scraper/plugin API is **not established** and must not be assumed.

For the Samsung Tizen 5.0 target, native persistent storage is used. IndexedDB
is relevant only to browser/WebAssembly builds; it is not the storage backend
for this native TPK.

## Release updates

The native update checker now reads releases from:

`https://github.com/akcizur/uniovio/releases`

For TPK40 library-only updates, the release must include an ARMv7 library asset
whose filename ends with `-tpk40-arm.so` and whose GitHub Release API metadata
contains a SHA-256 digest. The TPK40 updater deliberately rejects a library
without a digest. A release must also contain the full signed/reinstallable
TPK when the host shell changes.

Do not publish an upstream Nuvio binary under an ONIO release.

## License and attribution

ONIO is distributed under **GNU GPL v3.0**. The upstream root `LICENSE` is
retained. Preserve upstream copyright and license notices, identify material
changes, provide the corresponding source when conveying binaries, and retain
the notices for bundled third-party components.

The upstream project and its original authors retain credit for their work.
See [docs/UPSTREAM_AUDIT.md](docs/UPSTREAM_AUDIT.md) and
[docs/ONIO_REBRAND.md](docs/ONIO_REBRAND.md).

## Repository

- ONIO source: https://github.com/akcizur/uniovio
- Upstream source: https://github.com/iqui27/nuvio-native-legacy
- Issues: https://github.com/akcizur/uniovio/issues
