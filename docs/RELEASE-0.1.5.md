# LinkShift 0.1.5 — System links hidden by default

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.5.ru.md) | English

## What's new

### System links no longer clutter the list

- The "Disk Links" scanner tags every link with an `isSystem` flag:
  - the **Hidden** or **System** attributes (Windows compatibility junctions);
  - classic compat names: "Application Data", "Documents and Settings",
    "My Documents", "Local Settings", "Cookies", "SendTo", etc.
- Such links are **hidden** by default. The **"Show system links"** toggle in
  the tab toolbar reveals them with a "System" badge.
- System links have no "Revert to original" button — reverting a system
  junction is dangerous (these are Windows' own links, not yours). The
  "Open folder" button remains. The toggle setting is remembered.
- After a scan, the summary line shows how many system links are hidden:
  "hidden system links: N".

### Why you saw links that weren't yours before

- The old scanner filter only caught links with **both** attributes
  (Hidden **and** System); links with only one of the two attributes ended
  up in the list as "system links I didn't make". Now nothing is dropped
  silently: the scanner returns everything and classifies it, while the UI
  decides.

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `affd251aefe3ccc033730411c7d5ab63adf468893e8ea48af1569d9a2ad2b179` |
