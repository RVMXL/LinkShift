# LinkShift 0.1.6 — The stuck red banner and the quoteArg disk-root bug

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.6.ru.md) | English

## What's new

### Fixed — the endless red banner after an error

- Symptom: the move failed, the rollback completed ("Data restored from
  .bak"), but the red "Rollback: restoring data to its place" banner stayed
  on screen forever with a spinning indicator — it looked like unfinished
  work.
- Cause: on an error, the step chip was colored in, but nobody stopped its
  spinner.
- Now the chip is static (a dot instead of spinning), the caption under the
  steps changes to "Operation interrupted", details are in the notification.
  This affected all scenarios: a move, link rollback, batch move,
  "Revert to original".

### Fixed — the likely cause of the robocopy errors (code 16)

- Path escaping ate the trailing `\` of a drive root: `"D:\"` became `"D:"`,
  and robocopy reads that as the **drive's current folder**, not the root —
  the typical outcome is "serious error", code 16.
- If the move used a drive root as the source/destination — the path is now
  passed correctly.

### Added — robocopy diagnostics in the notification

- On a copy error, the toast now shows the last error line from the robocopy
  output ("· Robocopy: …"): no access, path not found, etc. — you can
  immediately see what robocopy disliked. It also works for the
  data-restoration error.

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `aac28e01f5b662a6bebfe7f1dfbb72d9046b6b67667885b5df6f2cfc6e663995` |
