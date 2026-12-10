package com.bgcbuilding.xuanyin

import org.json.JSONArray
import org.json.JSONObject

data class Site(val name: String, val latin: String, val tagline: String)

data class Category(val id: String, val name: String, val glyph: String, val desc: String)

data class Channel(
    val id: String,
    val name: String,
    val handle: String,
    val category: String,
    val glyph: String,
    val subscribers: Int,
    val videoCount: Int,
    val joined: String,
    val description: String
)

data class Video(
    val id: String,
    val title: String,
    val channelId: String,
    val category: String,
    val duration: Int,
    val views: Int,
    val publishedAt: String,
    val tags: List<String>,
    val description: String,
    val file: String?,
    val sourceId: String?,
    val thumb: String?,
    val uploader: String
) {
    /** Stream URL built from the media server configured in Settings. */
    val streamUrl: String?
        get() {
            if (file == null) return null
            val base = MediaConfig.base
            if (base.isEmpty()) return null
            return "$base/media/r2/$id.mp4?v=2"
        }

    val youtubeUrl: String?
        get() = sourceId?.let { "https://www.youtube.com/watch?v=$it" }

    /** Absolute thumbnail URL. */
    val thumbUrl: String?
        get() {
            val t = thumb
            if (!t.isNullOrEmpty()) {
                if (t.startsWith("http")) return t
                val base = MediaConfig.base
                if (base.isNotEmpty()) return "$base/$t"
            }
            return sourceId?.let { "https://i.ytimg.com/vi/$it/hqdefault.jpg" }
        }

    val durationText: String
        get() {
            val h = duration / 3600
            val m = (duration % 3600) / 60
            val s = duration % 60
            return if (h > 0) String.format("%d:%02d:%02d", h, m, s)
            else String.format("%d:%02d", m, s)
        }

    val viewsText: String
        get() = when {
            views >= 10_000 -> String.format("%.1f万次观看", views / 10_000.0)
            views >= 1_000 -> String.format("%.1f千次观看", views / 1_000.0)
            else -> "${views}次观看"
        }
}

data class Playlist(
    val id: String,
    val title: String,
    val desc: String,
    val category: String,
    val channelId: String,
    val videoIds: List<String>
)

data class XYContent(
    val site: Site,
    val categories: List<Category>,
    val channels: List<Channel>,
    val videos: List<Video>,
    val playlists: List<Playlist>
)

object ContentStore {
    val content: XYContent? by lazy { load() }

    private fun load(): XYContent? {
        return try {
            val json = Assets.read("content.json") ?: return null
            val root = JSONObject(json)
            XYContent(
                site = root.getJSONObject("site").let {
                    Site(it.getString("name"), it.getString("latin"), it.getString("tagline"))
                },
                categories = root.getJSONArray("categories").mapObjects { o ->
                    Category(
                        o.getString("id"), o.getString("name"),
                        o.optString("glyph"), o.optString("desc")
                    )
                },
                channels = root.getJSONArray("channels").mapObjects { o ->
                    Channel(
                        o.getString("id"), o.getString("name"), o.optString("handle"),
                        o.optString("category"), o.optString("glyph"),
                        o.optInt("subscribers"), o.optInt("videoCount"),
                        o.optString("joined"), o.optString("description")
                    )
                },
                videos = root.getJSONArray("videos").mapObjects { o ->
                    Video(
                        id = o.getString("id"),
                        title = o.getString("title"),
                        channelId = o.optString("channelId"),
                        category = o.optString("category"),
                        duration = o.optInt("duration"),
                        views = o.optInt("views"),
                        publishedAt = o.optString("publishedAt"),
                        tags = o.optJSONArray("tags")?.toStringList() ?: emptyList(),
                        description = o.optString("description"),
                        file = o.optNullableString("file"),
                        sourceId = o.optNullableString("sourceId"),
                        thumb = o.optNullableString("thumb"),
                        uploader = o.optString("uploader")
                    )
                },
                playlists = root.getJSONArray("playlists").mapObjects { o ->
                    Playlist(
                        o.getString("id"), o.getString("title"), o.optString("desc"),
                        o.optString("category"), o.optString("channelId"),
                        o.optJSONArray("videoIds")?.toStringList() ?: emptyList()
                    )
                }
            )
        } catch (e: Exception) {
            null
        }
    }

    val videos: List<Video> get() = content?.videos ?: emptyList()
    val channels: List<Channel> get() = content?.channels ?: emptyList()
    val categories: List<Category> get() = content?.categories ?: emptyList()
    val playlists: List<Playlist> get() = content?.playlists ?: emptyList()

    fun video(id: String): Video? = videos.firstOrNull { it.id == id }
    fun channel(id: String): Channel? = channels.firstOrNull { it.id == id }
    fun videosIn(category: String): List<Video> = videos.filter { it.category == category }
    fun videosByChannel(id: String): List<Video> = videos.filter { it.channelId == id }
    fun playlistVideos(p: Playlist): List<Video> = p.videoIds.mapNotNull { video(it) }

    /** Tracks that can actually be streamed right now. */
    val playable: List<Video> get() = videos.filter { it.streamUrl != null }

    /** Categories pinned to the bottom of the home feed, in this order. */
    private val trailingCategories = listOf("taoism", "buddhism")

    /**
     * Orders a shelf so tracks with hosted audio come first, then the rest.
     * Everything stays reachable; unplayable entries offer a YouTube link.
     */
    private fun shelfOrder(list: List<Video>): List<Video> =
        list.sortedWith(
            compareByDescending<Video> { it.streamUrl != null }
                .thenByDescending { it.views }
        )

    /** Home feed rows, YouTube Music style. */
    val homeRows: List<Pair<String, List<Video>>>
        get() {
            val rows = mutableListOf<Pair<String, List<Video>>>()
            // Prefer playable tracks at the top of each shelf, but keep the
            // whole catalogue browsable so the library keeps growing.
            val pool = videos
            val featured = shelfOrder(pool.filter { it.views > 200_000 })
            if (featured.isNotEmpty()) rows += "为你推荐" to featured.take(12)
            rows += "快速选择" to shelfOrder(pool).take(12)

            // Music first, then any other category, with 道教 / 佛教 last.
            val ordered = categories.sortedWith { a, b ->
                val ai = trailingCategories.indexOf(a.id)
                val bi = trailingCategories.indexOf(b.id)
                when {
                    ai >= 0 && bi >= 0 -> ai.compareTo(bi)
                    ai >= 0 -> 1
                    bi >= 0 -> -1
                    else -> 0
                }
            }

            for (cat in ordered) {
                val list = shelfOrder(pool.filter { it.category == cat.id })
                if (list.isNotEmpty()) rows += cat.name to list.take(12)
            }
            return rows
        }
}

/**
 * Reads a string that may be absent, JSON `null`, or empty.
 *
 * `optString` returns the literal text "null" for a JSON null, which would
 * otherwise look like a real value and produce bogus media URLs.
 */
private fun JSONObject.optNullableString(key: String): String? {
    if (isNull(key)) return null
    val value = optString(key)
    return value.ifEmpty { null }
}

private inline fun <T> JSONArray.mapObjects(transform: (JSONObject) -> T): List<T> {
    val out = ArrayList<T>(length())
    for (i in 0 until length()) out.add(transform(getJSONObject(i)))
    return out
}

private fun JSONArray.toStringList(): List<String> {
    val out = ArrayList<String>(length())
    for (i in 0 until length()) out.add(getString(i))
    return out
}
