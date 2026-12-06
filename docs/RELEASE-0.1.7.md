# LinkShift 0.1.7 — Cyrillic robocopy paths: the copy-dir.ps1 PowerShell wrapper

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.7.ru.md) | English

## What's new

### Fixed — the real cause of the copy errors (code 16)

- Root cause found: Neutralino passes the command line of the spawned process
  as **ANSI**, so a path with Cyrillic characters (a typical folder on a
  Russian Windows) turned into mojibake already at the robocopy launch level —
  robocopy could not find the source and exited with code 16. The previous
  fixes (escaping the drive root) did not help because the path itself was
  being corrupted.
- robocopy now runs inside the `copy-dir.ps1` PowerShell wrapper with Base64
  paths — like all other LinkShift operations: the path is not corrupted no
  matter what language the username is in.
- Copy progress works as before.

### Added — understandable robocopy errors (always in English)

- The hint in the toast is built from the language-independent
  "ERROR N (0x…)" string in the robocopy log and decoded with a table of
  Win32 codes in English:

  > `Robocopy: robocopy reported ERROR 2 (0x00000002): The system cannot
  > find the file specified — Accessing Source Directory C:\…`

  Numeric codes survive any encoding — the cause is visible even where there
  used to be diamonds. Typical codes are decoded: 2 — file not found,
  3 — path not found, 5 — access denied, 32 — the file is in use by another
  process, 87 — an invalid parameter, etc.
- The copy log is taken from the official Unicode robocopy log
  (`/UNILOG`, UTF-16): the localized error text and the path to the problem
  file are no longer corrupted.
- The same applies to the data-restoration error.

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `287eb77476d88486afaa54910042437f1898a87afe172452e7676cee401d6b31` |
