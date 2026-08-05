# KOReader → PocketBook sleep screen cover

A KOReader user patch that shows the **current book cover on the PocketBook sleep / lock screen**, replacing the default "ZZZ" image.

PocketBook reads that screen from `system/resources/Line/taskmgr_lock_background*.bmp`, and nothing writes those files. This patch copies KOReader's cover image there whenever it's updated.

It does **not** touch `system/logo/offlogo/pb_shutdownlogo.bmp` — that one is selectable in the firmware's own settings. For the shutdown image, set *Personalize → Logos → Power-off Logo* to **Random logo** and PocketBook will pick up KOReader's `cover.bmp`.

## Requirements

- PocketBook device
- KOReader **2026.03+** (hooks `CoverImage:updatePocketBookBootLogo`, added in [PR #14985](https://github.com/koreader/koreader/pull/14985))
- `coverimage` plugin enabled (ships with KOReader)

## Install

Copy `2-pocketbook-lockscreen-cover.lua` into:

```
/mnt/ext1/applications/koreader/patches/
```

Create the folder if needed, and keep the `2-` prefix — it sets load order. Restart KOReader, then open a book. `system/resources/Line/` is created automatically.

## Setup

With a book open: gear → **Screen → Cover image**

- Enable **Save book cover**
- Leave the path as `/mnt/ext1/system/logo/offlogo/cover.bmp`
- **Size, background and format** → scale, grey background, **BMP**

In PocketBook settings → *Saving Power*: **auto screen lock** on, **power off after** off.

## Known behaviour

PocketBook caches the lock image in memory. After starting a new book the sleep screen may show the previous cover until you power cycle. That's firmware behaviour, not fixable from KOReader.

## Tested on

PocketBook Era (PB700), firmware 6.8, KOReader v2026.07.1. Other models likely work but are untested.

## Uninstall

Delete the patch file, or create `patches/.patches_disabled` to disable all patches. The two generated `.bmp` files under `system/resources/Line/` can be removed too.

## Credits

Approach and paths come from the PocketBook community — see the [KOReader wiki](https://github.com/koreader/koreader/wiki/Coverimage#pocketbook-devices).

AGPL-3.0, matching KOReader.
