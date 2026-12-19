# LinkShift 0.1.9 — A history-write failure no longer rolls back a successful move

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.9.ru.md) | English

## What's new

### Fixed — the move looked like it failed: files on the target drive, no link, rollback error

- Cause: the Neutralino API `createDirectory` reports an error when the
  folder already exists. The link-history bookkeeping (creating
  `%APPDATA%\LinkShift`) hit this on every move after the very first
  one: the raw error fell into the general handler, the automatic
  rollback kicked in — it deleted the freshly created link, restored
  the `.bak` to the original place and sometimes failed to delete the
  partial copy on the target drive ("Some files are locked…"). The
  result: files on the target drive, the original folder back at the
  source, no link — and an `ERR_ROLLBACK_FAILED` toast that hid the
  root cause.
- The history folder check now tolerates an existing directory; a
  history-write failure can no longer roll back a verified move — the
  move completes and shows a warning that the entry was not saved (the
  "Restore as it was" button will not find this link automatically).

### Changed — precise cleanup diagnostics

- The backup-cleanup script no longer reports a blanket "Some files are
  locked": it returns the actual reason (access denied, sharing
  violation and others — as a language-independent Windows error code)
  and makes one retry pass for files briefly held by the antivirus or
  the indexer.

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `91bad3d238588e4122997fb3ea12180738ed099cce5869a7fcf0893b7dd264f4` |
