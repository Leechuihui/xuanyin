package com.bgcbuilding.xuanyin

import android.content.Context

/** Reads bundled JSON assets. Initialised once from Application/Activity. */
object Assets {
    private var appContext: Context? = null

    fun init(context: Context) {
        appContext = context.applicationContext
    }

    fun read(name: String): String? {
        val ctx = appContext ?: return null
        return try {
            ctx.assets.open(name).bufferedReader().use { it.readText() }
        } catch (e: Exception) {
            null
        }
    }
}
