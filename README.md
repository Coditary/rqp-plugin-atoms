# ATOMS

ReqPack wrapper for Scilab ATOMS toolboxes via batch Scilab CLI.

## Package Forms

- exact ATOMS toolbox names like `signal_processing`
- exact name + version requests like `signal_processing@1.2.3`
- local archives for `installLocal()`: `.zip`, `.bin.zip`, `.tar.gz`, `.tgz`

## Supported Actions

- `install()`
- `installLocal()`
- `remove()`
- `update()`
- `list()`
- `outdated()`
- `search()`
- `info()`

## Runtime And Cache Paths

Default shared roots:

- data: `a/atoms/.reqpack-data/atoms/`
- cache: `a/atoms/.reqpack-cache/atoms/`

Important subpaths:

- `scihome/` shared ATOMS user install root
- `scripts/` generated Scilab batch scripts
- `tmp/` temp files for Scilab and ATOMS downloads

Override with flags:

- `data-root=/path/to/reqpack-data-root`
- `cache-root=/path/to/reqpack-cache-root`
- `scilab-bin=/path/to/scilab-cli`

Useful flags:

- `section=user|allusers|all`
- `offline`
- `delete-archive`
- `no-system-update`

## Major V1 Limits

- prefers user-scoped installs through plugin-managed `SCIHOME`
- `outdated()` and some `info()` fields depend on `atomsShow()` output parsing
- remote repository metadata shape may vary across Scilab releases

## Test

```sh
rqp test-plugin --plugin ./run.lua --preset core
```
