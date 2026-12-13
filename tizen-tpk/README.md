# ONIO — Samsung Tizen native package

The first ONIO target is Samsung Tizen 5.0 (TVs from 2019). The native
`.tpk` package is built from the imported C / SDL2 / GLES2 application and the
dedicated Tizen 4/5 host in `NuvioTpk40`.

The internal directory and assembly name remain `NuvioTpk40` to avoid an
unnecessary rewrite of the upstream host project. The installed app identity
and user-facing package are ONIO.

## Build Tizen 4/5 only

```bash
NV_TPK_PACOTES=NuvioTpk40 bash tools/tpk.sh
```

Expected output:

```text
build/tpk/ONIO-0.1.0-NuvioTpk40.tpk
```

The TPK40 library is a separate ARMv7 softfp build without compiler TLS and
with the ELF hash table required by the Tizen 4/5 in-memory loader. Do not
substitute the Tizen 6+ library or package.

## Installed identity

- Package ID: `ONIOTV0001`
- Application ID: `ONIOTV0001.ONIO`
- Display label: `ONIO`
- Runtime/data ID: `space.onio.native`
- User data directory: `~/.onio` (or the platform-specific ONIO data path)

## Install

The package is unsigned by design. Sign it locally for the target TV's DUID
with [Apps2Samsung](https://github.com/Apps2Samsung/Apps2Samsung), then install
the signed package. Do not use a Nuvio certificate or reuse the Nuvio package
identity.

## Validation status

The source and package identity have been updated, but no ONIO TPK build or
physical-TV test has been completed yet. The first validation device is
Samsung UE50RU7092, Tizen 5.0.

See [the root README](../README.md) and
[the rebrand checklist](../docs/ONIO_REBRAND.md).
