package com.bgcbuilding.xuanyin

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import org.json.JSONObject
import java.util.Locale

/** Supported UI languages. Chinese is the source language. */
enum class XYLanguage(val code: String, val nativeName: String) {
    SYSTEM("system", "跟随系统"),
    ZH("zh", "简体中文"),
    EN("en", "English"),
    ES("es", "Español"),
    RU("ru", "Русский"),
    JA("ja", "日本語"),
    FR("fr", "Français");

    companion object {
        fun fromCode(code: String?): XYLanguage =
            entries.firstOrNull { it.code == code } ?: SYSTEM

        /** Resolve SYSTEM against the device's preferred language. */
        fun resolve(selection: XYLanguage): XYLanguage {
            if (selection != SYSTEM) return selection
            val tag = Locale.getDefault().language.lowercase()
            return when (tag) {
                "zh" -> ZH
                "en" -> EN
                "es" -> ES
                "ru" -> RU
                "ja" -> JA
                "fr" -> FR
                else -> EN
            }
        }
    }
}

/** Observable language state shared across the app. */
object Localizer {
    private const val PREFS = "xy_prefs"
    private const val KEY = "xy.language"

    private var prefs: android.content.SharedPreferences? = null
    private var tables: Map<String, Map<String, String>> = emptyMap()

    var selection: XYLanguage by mutableStateOf(XYLanguage.SYSTEM)
        private set

    var language: XYLanguage by mutableStateOf(XYLanguage.EN)
        private set

    fun init(context: Context) {
        prefs = context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        tables = loadTables()
        selection = XYLanguage.fromCode(prefs?.getString(KEY, null))
        language = XYLanguage.resolve(selection)
    }

    fun choose(value: XYLanguage) {
        selection = value
        language = XYLanguage.resolve(value)
        prefs?.edit()?.putString(KEY, value.code)?.apply()
    }

    /** Look up a key in the active language, falling back to Chinese then the key. */
    fun t(key: String): String =
        tables[language.code]?.get(key)
            ?: tables["zh"]?.get(key)
            ?: key

    private fun loadTables(): Map<String, Map<String, String>> {
        val raw = Assets.read("strings.json") ?: return emptyMap()
        return try {
            val root = JSONObject(raw)
            root.keys().asSequence().associateWith { lang ->
                val obj = root.getJSONObject(lang)
                obj.keys().asSequence().associateWith { obj.getString(it) }
            }
        } catch (e: Exception) {
            emptyMap()
        }
    }
}

/** Shorthand used throughout the UI. */
fun L(key: String): String = Localizer.t(key)
