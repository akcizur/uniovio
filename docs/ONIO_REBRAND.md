# ONIO rebrand implementation record

Date: 2026-12-13

## Scope of this pass

This pass establishes a separate ONIO application identity on the dedicated
`onio/rebrand` branch. It does not claim that the full UI artwork or all
inherited text has been rebranded.

## Identity changes

| Layer | ONIO value |
|---|---|
| C runtime / webOS app ID | `space.onio.native` |
| webOS display title | `ONIO` |
| webOS vendor | `akcizur` |
| webOS media client ID | `com.webos.media.client.onio` |
| Tizen native package ID | `ONIOTV0001` |
| Tizen native application ID | `ONIOTV0001.ONIO` |
| Tizen native label | `ONIO` |
| Tizen WebAssembly widget ID | `https://onio.tv/native` |
| Tizen WebAssembly application ID | `ONIOTV0001.ONIO` |
| Release repository | `akcizur/uniovio` |
| Version baseline | `0.1.0` |

The C runtime identity is intentionally separate from the Tizen package ID.
This allows the native application to own its own data and release identity.

## Local data isolation

The native production data directory changes from the upstream `.nuvio`
namespace to `.onio`. The developer temporary fallback is also isolated to
`/media/developer/temp/onio`. An explicit data root can be supplied through
`ONIO_DATA_DIR`.

Do not migrate or read the old Nuvio data directory automatically. ONIO must
not silently share or modify the original Nuvio installation's account state,
settings or cache.

References to a **Nuvio account/service** remain where they describe the upstream
account backend and compatibility contract, rather than the installed app's
brand. Login copy should therefore continue to make clear that the existing
Nuvio account is being used by the ONIO client.

## Updated source files

- `src/app_id.h`: production runtime ID and webOS media client ID.
- `src/dados.c`: ONIO-only native data path and environment override.
- `src/atualizacao.c`: ONIO release API/page, install log and Android APK filename.
- `deploy/app/appinfo.json`: ONIO title/vendor/ID and version `0.1.0`.
- `tools/tizen-config.xml`: ONIO widget/app IDs, name and version.
- `tizen-tpk/NuvioTpk40/tizen-manifest.xml`: ONIO package/app IDs and label.
- `tizen-tpk/NuvioTpk40/Program40.cs`: ONIO error/notice labels and support URL.
- `tools/tpk.sh`: ONIO TPK artifact filename prefix.
- `tests/dts_debug_identity.c`: updated identity assertions.
- `tests/dados-persistencia.c` and `.sh`: updated ONIO data-path fixtures.
- `src/main.c`: desktop/native window title.
- `src/ajustes.c`: user-facing labels for ONIO identity, update checks and help.
- `README.md` and `tizen-tpk/README.md`: ONIO project/build documentation.

## Build

The first target is Samsung Tizen 4/5:

```bash
NV_TPK_PACOTES=NuvioTpk40 bash tools/tpk.sh
```

Expected output:

```text
build/tpk/ONIO-0.1.0-NuvioTpk40.tpk
```

The package is not yet built or signed. The internal project folder remains
named `NuvioTpk40` because it is a build target identifier, not the installed
application identity.

## Release updater contract

The native TPK40 updater reads the latest GitHub Release from
`akcizur/uniovio`. Its binary-library matcher expects an asset filename ending
in `-tpk40-arm.so` and requires a SHA-256 digest in the release API response.
The build currently produces `build/tpk/libnuvio-tpk40.so`; release preparation
must copy/rename that file to an ONIO release asset, for example
`ONIO-0.1.0-tpk40-arm.so`. Do not upload a Tizen 6+ library for TPK40.

## Remaining work

- [x] Replace upstream legal/client-facing copy in the legal notice, crash alerts and onboarding guide.
- [x] Disable the inherited upstream `avisos.json` owner-notice feed until an ONIO-managed feed exists; retain the local developer override.

- [x] Disable inherited upstream Patreon/Ko-fi/Discord destinations until ONIO has its own official channels.
- [x] Update the first pass of user-facing ONIO labels, updater copy and Tizen host errors; a full application-wide string/accessibility audit remains open.

- [ ] Replace inherited Nuvio logos, banners, splash screens and icons with ONIO artwork.
- [ ] Audit visible app strings and accessibility labels for Nuvio product naming.
- [ ] Confirm every build target uses the intended runtime identity.
- [ ] Add an automated release preparation step for the TPK40 library asset.
- [ ] Run identity and storage tests.
- [ ] Build TPK40 with the supported SDK/container toolchain.
- [ ] Sign with the user's own Samsung certificate.
- [ ] Install and validate on Samsung UE50RU7092 / Tizen 5.0.
- [ ] Validate IPTV M3U and XMLTV sources on the TV.
- [ ] Complete third-party license inventory before distributing binaries.

## License and attribution

The upstream GPL-3.0 license remains in the root `LICENSE`. Preserve
copyright notices and third-party licenses. ONIO is an independent fork; it
must not be presented as an official NuvioMedia application.
