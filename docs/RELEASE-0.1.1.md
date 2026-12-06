# LinkShift 0.1.1 — Scan and cancel fixes from the 0.1.0 feedback

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.1.ru.md) | English

## What's new

### Fixed (based on 0.1.0 testing)

- **Scans no longer freeze**: when PowerShell exited, the promise was never resolved (an error while unsubscribing from events), and the interface stayed blocked forever. The promise is now guaranteed to resolve — a fallback process poll every 2 s was added, even if the exit event is lost
- **PowerShell no longer dies silently on some systems**: the command line was passed to Windows as ANSI, and a path with Cyrillic characters (a profile in %TEMP%) got corrupted. Temp scripts are written to `C:\Users\Public\LinkShift_tmp` — the path is always ASCII. If PowerShell still exits with an error, its stderr is now shown in the notification
- **"Stop" works**: the style used to disable the button while running, and the cancellation never reached the process. The button is now active during a scan and stops it immediately (an "Operation cancelled" notification appears)
- **Errors are shown in a human-readable way**: instead of "ERR_internal: ERR_internal" — localized text with diagnostics (which call, which code, the process's stderr)
- The scanner status line is cleared on an operation error
- Debug devtools are disabled in the release build; the 404 favicon is gone

### System requirements

- Windows 10/11 x64
- PowerShell 5.1 (built into Windows)

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `d2de8eb5e31dd8ff33604f5dc71bda7687583f9e9f26c3489dac91f4bd29dab4` |
