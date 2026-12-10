package com.bgcbuilding.xuanyin

import android.content.Context

/**
 * Runtime media-server configuration.
 *
 * The open-source build ships with no hard-coded host. A build may supply a
 * default through a gitignored `media_defaults.properties` asset; users can
 * always override it in Settings. The value never leaves the device.
 */
object MediaConfig {
    private const val PREFS = "xy_prefs"
    private const val KEY = "xy.mediaBase"

    private var prefs: android.content.SharedPreferences? = null

    fun init(context: Context) {
        prefs = context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    }

    /** Optional build-time default from `media_defaults.properties` (not committed). */
    private val bundledDefault: String by lazy {
        val raw = Assets.read("media_defaults.properties") ?: return@lazy ""
        raw.lineSequence()
            .firstOrNull { it.startsWith("base=") }
            ?.substringAfter("base=")
            ?.trim()
            ?: ""
    }

    /** Base URL without a trailing slash, e.g. `https://media.example.com`. */
    val base: String
        get() {
            // An empty stored value must fall back to the bundled default
            // rather than disabling playback.
            val stored = prefs?.getString(KEY, "") ?: ""
            val raw = stored.ifEmpty { bundledDefault }
            val trimmed = raw.trim()
            if (trimmed.isEmpty()) return ""
            return trimmed.removeSuffix("/")
        }

    val isConfigured: Boolean get() = base.isNotEmpty()

    fun setBase(value: String) {
        prefs?.edit()?.putString(KEY, value.trim())?.apply()
    }
}
