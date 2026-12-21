# LinkShift Changelog

[Русский](CHANGELOG.ru.md) | English

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versions follow [semantic versioning](https://semver.org/).
All versions before 1.0 are considered pre-release and are marked as such on the release page as well.

## [0.2.0] — 2026-12-21

### Fixed — "Restore as it was" failed on every attempt with `ERR_INTERNAL`

- Cause: the revert routine called `history.load`, an internal
  (non-exported) function of the history module. Every attempt to
  restore a moved folder — from the link history or from the
  "Links on drives" tab — crashed before the history entry was even
  read: `ERR_INTERNAL: history.load is not a function`, and nothing
  happened to the link or to the folders.
- The revert now resolves the history record through the module's
  public API (`findById` by record id, then `findByOriginalPath` by
  the original folder path). The restore transaction itself (removing
  the link, moving the data back with `robocopy /MOVE`, cleaning up
  the emptied target, deleting the history entry) was already correct
  and now actually runs.

## [0.1.9] — 2026-12-19

### Fixed — a successful move was rolled back by a history-write failure

- Cause: the Neutralino API `createDirectory` reports an error when the
  folder already exists. The link-history bookkeeping (creating
  `%APPDATA%\LinkShift`) hit this on every move after the very first one:
  the raw error fell into the general handler, the automatic rollback
  kicked in — it deleted the freshly created link, restored the `.bak`
  to the original place and sometimes failed to delete the partial copy
  on the target drive ("Some files are locked…"). The result looked like
  a data-moving failure: files on the target drive, the original folder
  back at the source, no link — and an `ERR_ROLLBACK_FAILED` toast that
  hid the root cause.
- The history folder check now tolerates an existing directory, and a
  history-write failure can no longer roll back a verified move: the
  move completes and shows a warning that the entry was not saved (the
  "Restore as it was" button will not find this link automatically).

### Changed — precise cleanup diagnostics

- The backup-cleanup script no longer reports a blanket "Some files are
  locked": it returns the actual reason (access denied, sharing violation
  and others — as a language-independent Windows error code) and makes
  one retry pass for files briefly held by the antivirus or the indexer.

## [0.1.8] — 2026-11-26

### Fixed — "Rollback: restoring data" after a successful move, .bak not deleted

- Cause: paths coming from drag-drop carry forward slashes (`C:/Users/...`),
  and `normalizePath` did not convert them. PowerShell forgives such paths,
  but the raw .NET APIs in `remove-link`/`delete-dir` treat a `\\?\`-prefixed
  path literally — `\\?\C:/...` produces "Could not find a part of the path".
  Backup cleanup failed, and then the rollback tried to remove the link with
  the same broken method and "restore" the .bak over the not-yet-removed link
  ("file already exists").
- `normalizePath` now always converts paths to canonical backslashes;
  `Get-LongPath` in `_lib.ps1` adds an extra safety check before prepending
  `\\?\`. This also fixes the "Revert to original" scenarios for older
  history entries with forward slashes.

### Changed — a cleanup failure no longer rolls back a successful move

- Previously, a crash in the .bak removal script fell through to the general
  handler and started a pointless rollback of a fully verified move (the copy
  and the link are already verified) — now it is a warning ("the backup is
  still there, at such-and-such a path, you can delete it manually"), and the
  move completes successfully. The backup path is stored in the history entry.
- On a rollback error, the details now show the root-cause code (`[ERR_…]`),
  not just the rollback steps; the wording of the rollback and leftover-backup
  errors has been rewritten to be calmer and more precise.
- The rollback no longer tries to rename the .bak over the not-yet-removed
  link (the guaranteed "already exists" is gone from the report).

## [0.1.7] — 2026-11-26

### Fixed — the real cause of the copy errors (code 16)

- Root cause found: Neutralino passes the command line of the spawned process
  as **ANSI**, so a path with Cyrillic characters (a typical user folder on a
  Russian Windows) turned into mojibake already at the robocopy launch level —
  robocopy could not find the source and exited with code 16. All other
  LinkShift operations have long run through Base64 arguments and never had
  this problem; copying was the only "raw" spawn.
- robocopy now runs inside the `copy-dir.ps1` PowerShell wrapper with Base64
  paths: the path is not corrupted no matter what language the username is in.
- Copy progress works as before (polling the destination).

### Added — understandable robocopy errors (always in English)

- The hint in the error toast is now built from the language-independent
  "ERROR N (0x…)" string in the robocopy log and decoded with the app's own
  table of Win32 codes in English: for example, "robocopy reported ERROR 2
  (0x00000002): The system cannot find the file specified — Accessing
  Source Directory C:\…". Numeric codes survive any encoding, so the cause is
  visible even where there used to be diamonds.
- The copy log is taken from the official Unicode robocopy log (`/UNILOG`,
  UTF-16) — the localized error text and the path to the problem file no
  longer turn into mojibake.
- The same applies to the data-restoration error.

## [0.1.6] — 2026-11-25

### Fixed
- **An endless red banner after a move error**: on failure, the step chip
  ("Rollback: restoring data to its place" and the like) was colored in, but
  its spinner kept spinning forever — it looked like unfinished work. Now the
  chip is static (a dot instead of spinning), and the caption under the steps
  changes to "Operation interrupted" (details are in the notification). This
  affected every error scenario: a move, link rollback, batch move.
- **The likely cause of the robocopy code 16 errors**: path escaping ate the
  trailing `\` of a drive root — `"D:\"` became `"D:"`, which robocopy reads
  as the **drive's current folder**, not the root (the typical outcome is
  "serious error", code 16). Drive roots are now escaped correctly.

### Added
- **robocopy diagnostics in the notification**: on a copy error, the toast now
  shows the last error line from the robocopy output ("· Robocopy: …"), so you
  can immediately see what exactly robocopy disliked (no access, path not
  found, etc.). It is also added on the data-restoration error.

## [0.1.5] — 2026-11-18

### Added
- **System links no longer clutter the list** ("Disk Links"): the scanner tags
  every link with an `isSystem` flag — based on the Hidden/System attributes
  (Windows compatibility junctions) and on the classic compat names
  ("Application Data", "My Documents", "Local Settings", etc.). Such links are
  **hidden** by default; the "Show system links" toggle in the toolbar reveals
  them with a "System" badge and without the "Revert to original" button —
  reverting a system junction is dangerous. The setting is remembered. The
  hint under the toolbar has been updated.

### Changed
- The scanner filter used to let through links with only one of the two
  attributes (Hidden or System) — those were exactly the ones that ended up
  in the list as "system links I didn't make". Now nothing is dropped
  silently: the scanner returns everything and classifies it, while the UI
  decides; after a scan, the summary line shows how many system links are
  hidden ("hidden system links: N").

## [0.1.4] — 2026-11-17

### Fixed
- **The scan reached the end, but the result never arrived** ("produced no
  JSON" at exit 0): the final JSON was written without a trailing newline
  (`[Console]::Out.Write`), while the app-side line parser assembles lines
  only by `\n` — the last line stayed in the buffer and was lost when the
  process exited. Progress did arrive (it is written via `WriteLine`) — hence
  "the scan started", but there was no result. Now: the output buffer is
  drained when the process exits (the tail is delivered as a regular line),
  and `Write-Json` writes with `WriteLine`.
- The E2E test bench now emulates exactly this scenario (a final JSON without
  `\n`) — a run against the real Neutralino server is PASS for both scanners.

### Interface
- **Bars above the "Junction" and "Symlink" captions**: it was a radio dot
  (`radio-dot`) collapsed into a vertical line — the card layout did not apply
  on some webviews, and an empty bordered inline element was drawn as a
  splinter above the caption. The dot is now forcibly round (`display:block` +
  `float:left`; the flex engine ignores float, so the layout does not change),
  and the distance between the dot and the text is set with margin instead of
  `gap`.

## [0.1.3] — 2026-11-17

### Fixed
- **The root of both previous scan errors**: only the scanner script itself
  was written to the temp folder, while its mandatory neighbor `_lib.ps1`
  (which each script dot-sources via `. "$PSScriptRoot\_lib.ps1"`) was not.
  PowerShell could not find the file and died: in 0.1.2 — immediately at the
  dot-source line, in 0.1.1 — later, at `Write-Json`. The app now writes
  `_lib.ps1` next to the script before every run.
- **Clean diagnostics in case `_lib.ps1` is missing**: before dot-sourcing,
  each script checks that the library exists and returns a machine-readable
  error ("_lib.ps1 was not written next to the script") which is shown in the
  interface, instead of an unreadable `CommandNotFoundException`.

### Why the tests did not catch this earlier
- The local test bench emulates the output of the PowerShell scripts (without
  executing them), so the missing neighbor file never showed up. To be honest:
  a full run on real PowerShell 5.1 is only possible on Windows.

## [0.1.2] — 2026-11-17

### Fixed
- **Scans crashed at the result-output stage** ("produced no JSON", with
  `CommandNotFoundException` on `Write-Json` in the details): PowerShell
  launched from a GUI app without a console threw an exception when setting
  the output encoding (`[Console]::OutputEncoding`) at the top of `_lib.ps1`;
  the exception cut the library load short, and the output functions were
  never defined. The setter is now wrapped in try/catch.
- **The admin check failed for the same reason** (the same setter in the
  inline script prefix) — hence the "run as administrator" hint on machines
  that already had the rights. Wrapped in try/catch as well.
- **PowerShell errors now arrive as a result**: a trap net was added — any
  terminating script error is returned over stdout as `{ok:false, message}`
  and shown in the interface as localized text, instead of "produced no JSON".
- **A safety net for an incomplete `_lib.ps1` load**: after the dot-source,
  each script checks that the functions exist and returns a machine-readable
  error instead of crashing with `CommandNotFoundException` on the final line.

### Known limitation
- If the encoding setter did not work (a machine without a console), the
  stderr text comes in the system encoding and may display as diamonds; this
  does not affect the scan result — the meaningful error text is now passed
  via JSON.

## [0.1.1] — 2026-11-17

### Fixed
- **Scans froze for good**: when PowerShell exited, the promise was never
  resolved (a TypeError in the event handler while unsubscribing), and the
  buttons stayed disabled forever. The promise is now guaranteed to resolve:
  the bug is fixed + a fallback process poll every 2 s was added, even if the
  exit event is lost.
- **PowerShell died instantly on some systems**: the command line was passed
  to CreateProcess as ANSI, and a path with Cyrillic characters (a profile in
  %TEMP%, a Russian username) turned into unreadable garbage. Temp scripts are
  now written to `C:\Users\Public\LinkShift_tmp` — the path is always ASCII;
  if unavailable, it falls back to %TEMP%.
- **The "Stop" button did not work**: the UI style disabled it while running,
  and `runScript` did not propagate the cancellation to the inner process. The
  button is now active during a scan and stops it immediately.
- **Errors were shown as "ERR_internal: ERR_internal"**: an internal
  `message` property shadowed the localized getter, and the toast got the bare
  error code. Error texts are now localized and include diagnostics —
  including stderr when PowerShell exited with an error.
- The scanner status line is cleared on an operation error.
- Debug devtools are disabled in the release build; the 404 favicon is gone.

### Other
- Updates are built in Release (ZIP) with the version patched into the EXE
  resources; the asset's SHA-256 is published in the release body and in this
  table.

## [0.1.0] — 2026-11-16

### Added
- Moving folders with automatic creation of a junction (mklink /J) or a
  symbolic link (mklink /D), with verification and rollback on failure.
- C drive scanner — search for large folders (system directories, the Windows
  tree, and links are ignored) with categorization and a "safe to move" mark.
- "Disk Links" — a tree walk without recursing into reparse points (protection
  against junction loops), showing the type and target of every link.
- Operation history (internal storage), re-creating a link from history.
- Light/dark theme, a Russian and English interface with switching on the fly,
  auto-start as administrator with a hint when rights are missing.
