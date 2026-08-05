# KOReader → PocketBook sleep screen cover

A KOReader user patch that shows the **current book cover on the PocketBook sleep / lock screen** (the one that replaces the "ZZZ" image).

## Why this exists

PocketBook has three separate images, and KOReader only covers two of them:

| Image | How it gets set | Needs this patch? |
|---|---|---|
| **Boot logo** | KOReader's `coverimage` plugin sets it natively, calling the firmware's `iv2sh WriteStartupLogo` | No |
| **Shutdown / power-off logo** | Firmware setting — *Personalize → Logos → Power-off Logo → **Random logo***, which picks from `system/logo/offlogo/` where KOReader writes `cover.bmp` | No |
| **Sleep / lock screen** | `system/resources/Line/taskmgr_lock_background*.bmp` — **nothing writes these** | **Yes** |

The first two are covered by the [official KOReader wiki](https://github.com/koreader/koreader/wiki/Coverimage#pocketbook-devices). This patch fills the third gap.

It deliberately **does not touch** `system/logo/offlogo/pb_shutdownlogo.bmp`. That file is selectable in the firmware's own settings, so overwriting it would fight your configuration for no benefit — *Random logo* already gets the cover onto the shutdown screen.

## Requirements

- A PocketBook device
- **KOReader 2026.03 or newer** — the patch hooks `CoverImage:updatePocketBookBootLogo`, which was added in [PR #14985](https://github.com/koreader/koreader/pull/14985)
- The `coverimage` plugin enabled (it ships with KOReader)

## Install

1. Copy `2-pocketbook-lockscreen-cover.lua` into KOReader's patches folder:

   ```
   /mnt/ext1/applications/koreader/patches/
   ```

   Create the `patches` folder if it doesn't exist. Keep the `2-` prefix — it controls load order (applied after UIManager is ready, before plugins load).

2. Restart KOReader.

3. Open a book. The cover is written on book open, book close and rotation changes.

`system/resources/Line/` is created automatically on the first write.

## Setup

**In KOReader** — open a book, then gear icon → **Screen → Cover image**:

- Enable **Save book cover**
- Leave the path at its default, `/mnt/ext1/system/logo/offlogo/cover.bmp`
- Under **Size, background and format**: scale, grey background, **BMP file format**

(The *Cover image* menu only appears with a book open — the plugin is `is_doc_only`.)

**In PocketBook settings**:

- *Personalize → Logos → Power-off Logo* → **Random logo** (for the shutdown image)
- *Saving Power* → **auto screen lock** on, **power off after** off — so the device sleeps rather than shutting down

## Known behaviour

**PocketBook caches the lock image in memory.** After starting a new book, the sleep screen may keep showing the previous cover until you power cycle the device. This is firmware behaviour and cannot be fixed from KOReader.

**It writes on every cover update.** The BMP is screen-sized and uncompressed (~2 MB on an Era), copied twice per update. Harmless, but it is not a trivial write.

## Tested on

- **PocketBook Era (PB700), firmware 6.8**
- KOReader v2026.07.1

Other PocketBook models are likely to work — the paths are firmware-wide, not model-specific — but are untested. Reports welcome.

## Uninstall

Delete the patch file. To disable all patches at once, create `patches/.patches_disabled`.

The two generated files can be removed with:

```
/mnt/ext1/system/resources/Line/taskmgr_lock_background.bmp
/mnt/ext1/system/resources/Line/taskmgr_lock_background_landscape.bmp
```

## Why a patch and not an edit

You can get the same result by adding two `ffiutil.copyFile` lines to `plugins/coverimage.koplugin/main.lua`. A KOReader update silently reverts that, and the sleep screen quietly stops updating with no obvious cause. A user patch survives updates.

## Credits

- The `taskmgr_lock_background` paths and the overall approach come from the PocketBook community — see the [KOReader wiki](https://github.com/koreader/koreader/wiki/Coverimage#pocketbook-devices) and [koreader/koreader#15178](https://github.com/koreader/koreader/issues/15178) for background on the native boot-logo integration.
- KOReader and its `coverimage` plugin are the work of the [KOReader project](https://github.com/koreader/koreader).

## License

AGPL-3.0, matching KOReader.
