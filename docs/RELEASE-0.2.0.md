# LinkShift 0.2.0 — "Restore as it was" works again

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.2.0.ru.md) | English

## What's new

### Fixed — restoring a moved folder failed on every attempt with `ERR_INTERNAL`

- Cause: the revert routine called `history.load`, an internal
  (non-exported) function of the history module. Every attempt to
  restore a moved folder — from the link history or from the
  "Links on drives" tab — crashed before the history entry was even
  read: `ERR_INTERNAL: history.load is not a function`, and nothing
  happened to the link or to the folders.
- The revert now resolves the history record through the module's
  public API: first by the record id (`findById`), then by the original
  folder path (`findByOriginalPath`). The restore transaction itself
  (removing the link, moving the data back with `robocopy /MOVE`,
  cleaning up the emptied target, deleting the history entry) was
  already correct and now actually runs.

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `2f6decf9751ef04eccfd874fe447be0eaffb37ab0d057101fe90828524633613` |
