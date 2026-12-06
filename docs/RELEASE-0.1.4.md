# LinkShift 0.1.4 — Lost final JSON and the radio-dot glitch

[Русский](https://github.com/RVMXL/LinkShift/blob/main/docs/RELEASE-0.1.4.ru.md) | English

## What's new

### Fixed — the scan ran to the end, but the result was lost

- Your screenshot showed "produced no JSON" at **exit 0**: the scan completed
  in full, but the final JSON was written without a trailing newline, while
  the app-side line parser assembles lines only by `\n` — the last line
  stayed in the buffer and was lost when the process exited. Progress did
  arrive (it is written via `WriteLine`) — hence "the scan started", but
  there was no result.
- Now the output buffer is **drained when the process exits** (the tail is
  delivered as a regular line), and `Write-Json` writes with a trailing
  newline.
- The E2E test bench now emulates exactly this scenario (JSON without `\n`) —
  a run against the real Neutralino server is PASS for both scanners.

### Interface — bars above "Junction" and "Symlink"

- It was a radio dot (`radio-dot`) collapsed into a vertical line: the card
  layout was not applied on your webview, and an empty bordered inline
  element was drawn as a splinter above the caption (the color is the accent
  one, which is why the dot of the "selected" option was blue).
- The dot is now forcibly round (`display:block` + `float:left`; the flex
  engine ignores float, so nothing changes on modern systems), and the
  distance to the text is set with margin instead of `gap`. Check it on
  0.1.4 — the captions should look like this: a round dot to the left of the
  caption, no bar.

## SHA-256

| File | SHA-256 |
| --- | --- |
| `linkshift-win_x64.zip` | `2c9b2a40533326c8a86377922ef0e1233f0902844c9c94a58da3baffb27f47ec` |
