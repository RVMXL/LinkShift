# LinkShift 0.1.8 — Drag-drop slashes: normalizePath and a safer rollback

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.8.ru.md) | English

## What's new

### Fixed — "Rollback: restoring data" after a successful move, .bak not deleted

- Cause: paths coming from drag-drop carry forward slashes (`C:/Users/...`),
  and `normalizePath` did not convert them. PowerShell forgives such paths,
  but the raw .NET APIs in `remove-link`/`delete-dir` treat a `\\?\`-prefixed
  path literally — `\\?\C:/...` produces "Could not find a part of the path".
  Backup cleanup failed, and then the rollback tried to remove the link with
  the same broken method and "restore" the .bak over the not-yet-removed
  link ("file already exists"). The move itself was fully successful: the
  copy is verified, the link works — space is freed by manually deleting the
  leftover `.bak`.
- `normalizePath` now always converts paths to canonical backslashes;
  `Get-LongPath` in `_lib.ps1` adds an extra safety check before prepending
  `\\?\`. This also fixes the "Revert to original" scenarios for older
  history entries with forward slashes.

### Changed — a cleanup failure no longer rolls back a successful move

- Previously, a crash in the .bak removal script fell through to the general
  handler and started a pointless rollback of a fully verified move — now it
  is a warning ("the backup is still there, at such-and-such a path, you can
  delete it manually"), and the move completes successfully. The backup path
  is stored in the history entry.
- On a rollback error, the details show the root-cause code (`[ERR_…]`);
  the wording of the rollback and leftover-backup errors has been rewritten
  to be calmer and more precise; the rollback no longer tries to rename the
  .bak over the not-yet-removed link.

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `d55d1465ed24add3f2abeb253d1bc26c1578fb8677fe835be196a712f132a919` |
