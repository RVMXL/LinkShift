# LinkShift

[Русский](README.ru.md) | English

A lightweight desktop tool for safely moving heavy folders, caches, and games to another drive using `mklink`. Data is transferred with `robocopy` (with access rights and attributes), a symbolic link (junction / symlink) is placed where the original folder used to be, and programs keep "thinking" that nothing has changed.

An offline utility: no analytics, no servers, no telemetry. Built on [Neutralinojs](https://neutralino.js.org) — the executable weighs a few megabytes, and the interface is plain HTML/CSS/JS with no frameworks.

## Interface

Four tabs in the Windows 11 style (Fluent/Mica: acrylic surfaces, rounded corners, light and dark themes with the choice remembered):

- **Move** — folder selection (dialog, manual input, or Drag-and-Drop right into the window), a target directory on another drive, link type choice (junction/symlink), confirmation, and a step-by-step progress bar with percentages and bytes.
- **C Drive Scanner** — the "Find heavy folders" button: Chrome/Edge/Yandex caches, Telegram Desktop, Discord, NVIDIA/AMD/Steam shaders, and any folders under `%LOCALAPPDATA%`/`%APPDATA%` heavier than a set threshold. A table with checkboxes, "safe to move / do not move" marks, and batch moving of the selected folders.
- **Disk Links** — all junctions/symlinks in the selected folder (`%USERPROFILE%` by default), including ones created manually via `mklink` outside the app: path, target, type, and an "external" or "created in LinkShift" mark. The **"Revert to original"** button works for external links too: it removes the link and returns the files from the target drive (if the target is unavailable, it offers to remove only the link). Windows' hidden system links and `C:\Windows` are filtered out.
- **History** — all links created by the app; the **"Revert to original"** button removes the link (`rmdir`), moves the files back to the original drive, and deletes the entry from history.

The **RU/EN** language switcher works without reloading the app.

## Key features

- **"Move and link" mode** — a safe transaction: space check → rename to `.bak` (a lock test) → `robocopy` copy → `mklink` → link verification → `.bak` removal. An error at any step rolls everything back to the original state.
- **Data loss protection** — a folder locked by a running program is detected at the rename step: the copying does not even start.
- **The scanner ignores already created links** (the `ReparsePoint` attribute) — such a folder cannot be suggested for a second move.
- **The "Disk Links" tab** — an inventory of all links (including manually created ones) with a fast C# tree walk that does not descend into reparse points — Windows junction loops are excluded by design; external links are rolled back with the same transaction as app-created links (space check → link removal → `robocopy /MOVE` back → cleanup of the empty target).
- **Admin rights check** at startup and a restart via UAC (`Start-Process -Verb RunAs`). A junction (`mklink /J`) works without admin rights too; a symlink (`/D`) requires them — without them, it falls back to a junction with a warning.
- **UTF-8 with no surprises** — all paths (Cyrillic, spaces, `%ENV%`) are passed to PowerShell via Base64, and console output is forced to UTF-8 (`chcp 65001` + `[Console]::OutputEncoding`).
- **RU/EN localization** via JSON dictionaries.

## How it works

```
C:\Heavy Folder   ── robocopy ──►  D:\LinkShift\Heavy Folder    (real data)
       │
       └─ mklink /J ──►  C:\Heavy Folder  →  D:\LinkShift\Heavy Folder
                         (junction: programs see the folder as before)
```

The transaction and its rollback are implemented in `resources/js/symlinkManager.js`, the scanner in `resources/js/storageScanner.js`, and all Windows command-line work in the ASCII-only PowerShell scripts `resources/ps/*.ps1` (PowerShell 5.1 reads BOM-less files in the system encoding, so all dynamic data reaches the scripts via Base64).

## Requirements

- Windows 10 / 11 (x64)
- [Node.js](https://nodejs.org) — needed for development only (the `neu` CLI)
- Administrator rights — optional, but recommended (full NTFS ACLs via `/COPY:DATS` and `mklink /D`)

## Installation and running

### Prebuilt build

1. Download the Windows archive from the [Releases](https://github.com/RVMXL/LinkShift/releases) page (`linkshift-win_x64.zip`).
2. Unpack it into any folder and run `linkshift.exe`.
3. SmartScreen may warn about an unknown publisher — "More info" → "Run anyway" (the app has no signing certificate).

### From source

1. Install the Neutralinojs CLI:
   ```bash
   npm install -g @neutralinojs/neu
   ```
2. Download the binaries and the client library (matching the version from `neutralino.config.json`):
   ```bash
   neu update
   ```
3. Run in development mode:
   ```bash
   neu run
   ```
   or via npm scripts: `npm run deps` → `npm run start`.

## Building from source

```bash
neu update
neu build --release
```

The finished artifacts appear in `dist/linkshift/` (`linkshift-win_x64.exe` + `resources.neu`). The build can be done on any OS.

## Repository structure

| Path | Purpose |
| --- | --- |
| `neutralino.config.json` | Neutralinojs 6.10.0 configuration: permissions (`os.*`, `filesystem.*`, `window.*`), the window, CLI parameters |
| `resources/index.html`, `resources/style.css` | Interface: the "Move / C Drive Scanner / Disk Links / History" tabs, Fluent styling, themes |
| `resources/js/ui.js` | Interface logic: router, state, RU/EN without a reload, progress, Drag-and-Drop |
| `resources/js/symlinkManager.js` | Admin rights, the move transaction, rollback (including external links), link history |
| `resources/js/storageScanner.js` | The "space eater" scanner and a scan of all links on the drive |
| `resources/js/core/exec.js` | Process launching: Base64 arguments, `-EncodedCommand`, streaming output, timeouts, cancellation |
| `resources/js/core/ps.js` | Registry of PowerShell scripts: temp files, the `##P##` progress protocol |
| `resources/js/core/fsinfo.js` | Tree size, free space, link type |
| `resources/js/core/history.js` | The `links_history.json` journal in `%APPDATA%\LinkShift` |
| `resources/js/core/i18n.js` | RU/EN localization and errors with codes (`AppError`) |
| `resources/ps/*.ps1` | ASCII-only transaction, scanner, and link-search scripts (PowerShell 5.1) |
| `resources/locales/ru.json`, `en.json` | Interface dictionaries |
| `TESTING.md` | A step-by-step plan for verifying the logic on Windows |
| `docs/` | Per-version release notes: `RELEASE-<version>.md` (EN, release body) + `RELEASE-<version>.ru.md` (RU) |

## Development status

- ✅ **Sprint 1** — architecture, configuration, system modules (`symlinkManager.js`, `storageScanner.js`), the PowerShell layer, UTF-8/Base64, history, admin rights.
- ✅ **Sprint 2** — the Windows 11 interface: the "Move", "C Drive Scanner", and "History" tabs, progress bar, Drag-and-Drop, themes, RU/EN.
- ✅ **Sprint 3** — the "Disk Links" tab: an inventory of all junctions/symlinks (including manually created ones) and their rollback; version 0.1.0.

## Releases

- The first version is **0.1.0**; all releases before 1.0 are published as **pre-release**.
- The release name is simply `LinkShift <version>`, with nothing extra.
- Distribution is **Windows only**: `mklink`, junctions, and `robocopy` are NTFS/Windows technologies; on macOS and Linux the system layer (PowerShell scripts) is unavailable, so no builds are published for them.

## Security and limitations

- Moving drive roots, `C:\Windows`, and `Program Files` is blocked at the validation level.
- Nested links are not copied (`robocopy /XJ`) and are not walked when measuring sizes — neither data nor bytes are duplicated through someone else's junction.
- `.bak` removal runs in two passes: nested reparse points are detached first, and only then comes the recursive deletion — the classic `Remove-Item -Recurse` trap through a junction is excluded.
- If some files in `.bak` are locked and were not deleted, the transaction still counts as successful (the link already works), but `.bak` is kept and mentioned in a warning — data stays duplicated until checked manually.
- robocopy exit codes 0–7 are normal; 8 and higher mean an error with a full rollback.
- The app contains no telemetry and does not send any data anywhere; the link journal is stored locally only.

## Data folder

| What | Path |
| --- | --- |
| Link history | `%APPDATA%\LinkShift\links_history.json` |

## License

[Apache-2.0](LICENSE) © 2026 RVMXL. Third-party components and their licenses are listed in [NOTICE](NOTICE) (Neutralinojs — MIT).

## Support

If the project turned out to be useful, you can support the author:

* **USDT (TRC-20):** `TCq2uVAyJXj8nhA9vZuE1PPMCVq7zVKUo6`
* **TON / USDT (TON):** `UQCgJWZwDLIZ9DTHslrPIFtrx1grTxR1I9Hm1hlnnlVtkTnG`
* **Solana (SOL / USDT):** `CGEmjACKaVNMVkSmurbz9eNT2jD7eHyuA8qdwLogN5Zz`
* **Monero (XMR):** `47bFVBzXMreKg4TFyFWrS6DPGG762dDnb23a2brw7pXxAHztfBBh1EKjTbCNDmUe4i6TsiLjBVB46b9NYZhJ4hL8QhP5oRy`
* **Bitcoin (BTC):** `bc1qax6cc08q5p0l944de4kapnangzw69nuzd9f53e`
* **Ethereum (ETH):** `0x72f0d50a7b88cc10D48015135215A2b1BD81AD0E`
