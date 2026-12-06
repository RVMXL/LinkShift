# LinkShift 0.1.2 — Scan crash fix: OutputEncoding in a console-less process

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.2.ru.md) | English

## What's new

### Fixed (the cause of the error from the screenshot is found)

- **Scans crashed at the result-output stage**: the toast showed
  `Write-Json` → `CommandNotFoundException`. Cause: PowerShell launched
  from a GUI app runs without a console, and setting the output encoding
  (`[Console]::OutputEncoding`) at the top of `_lib.ps1` threw an exception;
  the library load was cut short, the output functions were never defined —
  and the scan, having fully done its job, died on the last line. The setter
  is now wrapped in try/catch
- **The admin check failed via the same chain** (the same setter in the
  inline script) — hence the extra "run as administrator" hint. Also wrapped
  in try/catch
- **PowerShell errors now arrive as a result**: the trap net returns any
  terminating error over stdout as `{ok:false, message}` — the interface
  shows localized text instead of "produced no JSON"
- **A safety net in every script**: after `_lib.ps1` is loaded, the presence
  of the functions is checked; on an incomplete load, a machine-readable
  error is returned

### Known limitation

- On systems where the encoding setter does not work, PowerShell's service
  stderr may display as diamonds — that is cosmetic and does not affect the
  scan result: the meaningful error text is now passed via JSON to stdout

### What we will ask for during testing

- Both scanners must finish with a list of results; if something crashes,
  the toast text now contains the specific reason (please send a screenshot)

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `f2cc2ad684cb7c0e36a305ed3932c39d98f2c3b0ea99ce573c73804bd5c6fcd1` |
