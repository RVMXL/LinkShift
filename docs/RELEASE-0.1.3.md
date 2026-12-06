# LinkShift 0.1.3 — Root fix for scans: _lib.ps1 written next to the script

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.3.ru.md) | English

## What's new

### Fixed — the root cause of both previous scan errors is found

- **Only the scanner script itself** was written to the temp folder, while its
  mandatory neighbor `_lib.ps1`, which each script dot-sources with the line
  `. "$PSScriptRoot\_lib.ps1"`, was not. PowerShell could not find the file
  and died:
  - in **0.1.2** — immediately at the dot-source line (`CommandNotFoundException`
    on `C:\Users\Public\LinkShift_tmp\_lib.ps1` — visible in your screenshot);
  - in **0.1.1** — later, already at `Write-Json` (the same cause, one line above).
- The app now writes `_lib.ps1` next to the script before every run — the scan
  carries the result through to the end.
- **Clean diagnostics**: before dot-sourcing the library, each script checks
  that it exists; if the file is missing, a readable error goes to the
  interface instead of an unreadable `CommandNotFoundException`.

### An honest note about testing

- The local test bench emulates the output of the PowerShell scripts without
  executing them, so the missing neighbor file never showed up in testing.
  A full run on real PowerShell 5.1 is only possible on Windows — that is why
  we are checking via your screenshots.

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `1187996e59421b09d165dc36943cb5770dfea5b4642d84e1797ba5dd195d6bec` |
