# API

## Behavior Summary

- `install()`: runs `atomsInstall()` for each requested toolbox, default section `user`
- `installLocal()`: forces ATOMS offline mode and installs one local archive with `atomsInstall(file)`
- `remove()`: runs `atomsRemove()` with optional `delete-archive`
- `update()`: runs `atomsUpdate()` for all or selected installed toolboxes
- `list()`: maps `atomsGetInstalled()` rows to ReqPack package items
- `outdated()`: compares installed versions with latest version parsed from `atomsShow()`
- `search()`: maps `atomsSearch()` rows to ReqPack search items
- `info()`: merges local installed data with remote metadata parsed from `atomsShow()`

## Supported Flags

- `data-root=/path`
- `cache-root=/path`
- `scilab-bin=/path`
- `section=user|allusers|all`
- `offline`
- `delete-archive`
- `no-system-update`

## Notes

- plugin uses one shared ReqPack-managed `SCIHOME` for deterministic user installs
- remote operations pin locale and disable user startup and ATOMS autoload side effects
- if `scilab-cli` is unavailable, plugin falls back to `scilab -nwni`
