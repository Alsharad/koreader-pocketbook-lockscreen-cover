--[[
    PocketBook: use the current book cover as the SLEEP / LOCK screen.

    PocketBook has three separate images, and only this one is unhandled:

      boot logo      - KOReader's coverimage plugin already sets it natively,
                       by calling the firmware's `iv2sh WriteStartupLogo`.
      shutdown logo  - a firmware setting. Personalize -> Logos -> Power-off
                       Logo -> "Random logo" makes it pick from
                       system/logo/offlogo/, which is where coverimage writes
                       cover.bmp. No patch needed; see the KOReader wiki.
      sleep / lock   - system/resources/Line/taskmgr_lock_background*.bmp.
                       Nothing writes these. That is what this patch does.

    It hooks CoverImage:updatePocketBookBootLogo, which the plugin calls from
    all four of its cover-write paths (book open, book close, rotation), and
    copies the freshly written cover to both lock-screen files.

    Deliberately does NOT touch system/logo/offlogo/pb_shutdownlogo.bmp. That
    file is selectable in the firmware's own settings, so overwriting it would
    fight the user's configuration for no benefit -- "Random logo" already
    achieves the cover-on-shutdown result.

    Written as a user patch rather than an edit to
    plugins/coverimage.koplugin/main.lua, because a KOReader update would
    silently revert a direct edit.

    NOTE: PocketBook caches the lock image in memory. After starting a new book
    you may need a power cycle before the new cover appears on the sleep screen.
--]]

local userpatch = require("userpatch")

local LINE_DIR = "/mnt/ext1/system/resources/Line"
local TARGETS = {
    LINE_DIR .. "/taskmgr_lock_background.bmp",
    LINE_DIR .. "/taskmgr_lock_background_landscape.bmp",
}

userpatch.registerPatchPluginFunc("coverimage", function(plugin)
    local Device  = require("device")
    local ffiutil = require("ffi/util")
    local lfs     = require("libs/libkoreader-lfs")
    local logger  = require("logger")

    if not Device.isPocketBook() then return end

    -- fires once per plugin instantiation; don't wrap ourselves repeatedly
    if plugin.__pb_lockscreen_patched then return end

    local orig = plugin.updatePocketBookBootLogo
    if type(orig) ~= "function" then
        logger.warn("pb-lockscreen: updatePocketBookBootLogo missing, patch skipped")
        return
    end
    plugin.__pb_lockscreen_patched = true

    -- lfs.mkdir has no -p, so walk the two levels we need
    local function ensureDir(path)
        if lfs.attributes(path, "mode") == "directory" then return true end
        return lfs.mkdir(path) and true or false
    end

    plugin.updatePocketBookBootLogo = function(self)
        -- boot logo first: never let our addition break the original behaviour
        orig(self)

        local src = self.cover_image_path
        if type(src) ~= "string" or lfs.attributes(src, "mode") ~= "file" then
            logger.warn("pb-lockscreen: no cover at", tostring(src))
            return
        end

        ensureDir("/mnt/ext1/system/resources")
        if not ensureDir(LINE_DIR) then
            logger.warn("pb-lockscreen: cannot create", LINE_DIR)
            return
        end

        for _, dst in ipairs(TARGETS) do
            local ok, err = pcall(ffiutil.copyFile, src, dst)
            if ok then
                logger.dbg("pb-lockscreen: wrote", dst)
            else
                logger.warn("pb-lockscreen: copy failed", dst, tostring(err))
            end
        end
    end

    logger.info("pb-lockscreen: patched coverimage -> also writes sleep screen")
end)
