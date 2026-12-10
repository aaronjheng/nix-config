---
name: ddc-display
description: >-
  Diagnose and align multi-monitor tint / white-point differences on macOS
  (Apple Silicon) over DDC/CI with m1ddc. Use when external displays of the
  same model look different in color temperature, when a panel turns
  unexpectedly warm or cool, when auditing DDC / ICC / True Tone / Night Shift
  layers, or when reading and writing color temperature presets, RGB gains,
  black level, luminance or contrast on external displays. Covers this repo's
  patched m1ddc (temp / gamma / blackv controls) and the audit procedure that
  traced a dual-LS27A800U mismatch to a 5000K color-temperature preset.
---

# DDC display audit and alignment (macOS, Apple Silicon)

## Tooling in this repo

- `macos/pkg/m1ddc/` builds upstream m1ddc 1.3.4 plus `temp-vcp.patch`, which
  adds three color-related controls upstream lacks:
  - `temp` — VCP 0x14, color temperature preset (read and write)
  - `gamma` — VCP 0x72, gamma (many displays, including Samsung LS27A800U, do not implement it)
  - `blackv` — VCP 0x6C, video black level V
- Apply the build with `just rebuild` in this repo; the binary lands on PATH
  (`/etc/profiles/per-user/<user>/bin/m1ddc`).
- `ddcctl` is broken on current macOS (`E: Failed to acquire framebuffer
  device`). Do not reach for it.

## Display addressing

- Display numbers from `m1ddc display list` are enumeration order and **swap
  when cables are re-plugged**. Never hardcode them across sessions.
- Use stable selection: `m1ddc display uuid=<UUID> get luminance`. Get UUIDs
  with `m1ddc display list detailed`; correlate sides with the origins in
  `/Library/Preferences/com.apple.windowserver.displays.plist` (block order:
  CurrentInfo first, UUID last within each display block).

## Audit procedure when same-model panels look different

Compare every layer in this order; stop at the first layer that differs.

1. **DDC diff** — for each panel read `luminance`, `contrast`, `temp`,
   `red`, `green`, `blue`, `blackv`. Any mismatch is a panel-side setting.
2. **ICC byte compare** — `shasum /Library/ColorSync/Profiles/Displays/*.icc`,
   then diff the tag tables. Color tags (`rTRC/gTRC/bTRC`, `rXYZ/gXYZ/bXYZ`,
   `wtpt`, `vcgt`) must be identical. The `mmod` tag differs **by design** (it
   embeds the display UUID); ignore it.
3. **System parameters** — `system_profiler SPDisplaysDataType`
   (resolution/refresh/mirror), Night Shift off, True Tone (原彩显示) state.

## VCP 0x14 color temperature preset — the usual culprit

MCCS values: 1 = sRGB, 2 = native, 3 = 4000K, 4 = 5000K, 5 = 6500K,
6 = 7500K, 7 = 8200K, 8 = 9300K, 10 (0x0A) = User 1, 11 (0x0B) = User 2.

- Stock m1ddc cannot read or write 0x14; this repo's patched build can:
  `m1ddc display <sel> get temp` / `set temp 5`.
- A panel sitting on a "User" preset or on 5000K looks warm while every
  macOS-level setting reads identical — check `temp` first in any tint
  mismatch.
- Samsung's "Standard 6500K" is value 5.
- Gamma is VCP **0x72**; 0x73 is LUT Size. Easy to misremember.

## Write semantics and persistence

- On Samsung LS27A800U panels, DDC writes persist in the per-input profile
  (same storage as OSD changes) and survive sleep/wake. A DDC write is
  OSD-equivalent and durable; no launchd re-apply agent is wanted.
- Read back after every write: `m1ddc display <sel> get <control>`.
- Verify persistence after a real sleep/wake cycle before trusting a write.
- Changing presets or gains via DDC can also be done in the OSD menu
  (Picture → Color); OSD is the fallback if DDC ever stops persisting.

## What is genuinely unobtainable

- **True Tone (原彩显示) state** — managed by CoreBrightness; no CLI, no
  plist, no API. The user checks the toggle in System Settings → Displays.
  It affects only the built-in display, varies with ambient light, and its
  effect is invisible to screenshots and ICC (it applies at the end of the
  display pipeline).
- **Rendered white points** — need a colorimeter; none on this machine.
  Settings are inputs, not measured output.
- **Built-in eDP panel** — no DDC at all; m1ddc does not apply.
- **Samsung firmware internals** — per-mode color curves, OSD gamma menu
  codes, Eye Saver state are not DDC-exposed.

## Owner preferences (hard)

- **Zero system-side compensation**: True Tone off, Night Shift off,
  byte-identical factory ICC on every panel. Never propose ICC recalibration,
  True Tone, or Night Shift as fixes for panel-to-panel differences — fix at
  the panel level (DDC or OSD) or accept the native difference.
- m1ddc is used for detection and adjustment only; no daemons, no agents.
- After panel-level writes, read back and let the owner eyeball the result
  before calling it done.
