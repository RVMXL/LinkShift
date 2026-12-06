# LinkShift 0.1.0 — Sprint 3 — the Disk Links tab

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.0.ru.md) | English

## What's new

### Sprint 3 — the "Disk Links" tab

- The new tab shows **all junctions/symlinks** in the selected folder (`%USERPROFILE%` by default), including links created manually via `mklink` outside the app
- For each link: path, target, type (junction/symlink), and an "External link" / "Created in LinkShift" mark
- **"Revert to original" works for external links too**: the same safe transaction — free space check → link removal → `robocopy /MOVE` back to the original drive → cleanup of the empty target. If the target is unavailable, removing only the link is offered
- A fast C# tree walk without descending into reparse points — Windows junction loops are excluded by design; hidden system links ("Application Data" and the like) and `C:\Windows` content are filtered out
- Reverting links created by the app goes through the journal: the history entry is deleted automatically

### Versioning

- First version: **0.1.0**
- All releases before 1.0 are published as **pre-release**
- Distribution is Windows only: `mklink`, junctions, and `robocopy` are NTFS/Windows technologies; on macOS and Linux the system layer (PowerShell scripts) is unavailable

### Sprints 1–2 (in brief)

- The safe "Move and link" transaction: space check → rename to `.bak` (a lock test) → robocopy `/COPY:DATS /XJ` → `mklink /J` or `/D` → verification → `.bak` removal; automatic rollback on any error
- Heavy folder scanner: Chrome/Edge/Yandex caches, Telegram, Discord, NVIDIA/AMD/Steam shaders, batch moving of the selected folders
- Link history with rollback, a Windows 11 interface (RU/EN, themes, Drag-and-Drop)

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `f0310b536baf2bce90345a8c4d118f47f3b03e94c50c9a259b89c706a9b832ad` |

> **Note (added at the 0.1.1 release):** this version's archive was rebuilt with hot fixes during 0.1.0 testing — the SHA-256 in the table below matches the current archive on the page. The full list of fixes and the entire update history are in [CHANGELOG.md](https://github.com/RVMXL/LinkShift/blob/main/CHANGELOG.md) and in the [v0.1.1](https://github.com/RVMXL/LinkShift/releases/tag/v0.1.1) release.
