package com.bgcbuilding.xuanyin

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

enum class RepeatMode { OFF, ALL, ONE }

/**
 * Native audio player built on Media3 ExoPlayer.
 *
 * State is exposed as Compose-observable properties so the UI recomposes
 * without an extra ViewModel layer.
 */
object PlayerEngine {
    private var player: ExoPlayer? = null
    private val scope = CoroutineScope(Dispatchers.Main + Job())
    private var ticker: Job? = null

    var current: Video? by mutableStateOf(null)
        private set
    var isPlaying: Boolean by mutableStateOf(false)
        private set
    var position: Double by mutableStateOf(0.0)
        private set
    var duration: Double by mutableStateOf(0.0)
        private set
    var queue: List<Video> by mutableStateOf(emptyList())
        private set
    var repeatMode: RepeatMode by mutableStateOf(RepeatMode.OFF)
    var isShuffled: Boolean by mutableStateOf(false)
    /** Set when the tapped track has no hosted audio file. */
    var unavailable: Video? by mutableStateOf(null)
        private set

    val isVideo: Boolean get() = current?.file != null
    val canPlay: Boolean get() = current?.streamUrl != null

    /** True when the current item is played through the YouTube embed. */
    val usesEmbed: Boolean
        get() {
            val cur = current ?: return false
            return cur.streamUrl == null && !cur.sourceId.isNullOrEmpty()
        }

    fun init(context: Context) {
        if (player != null) return
        val exo = ExoPlayer.Builder(context.applicationContext).build()
        exo.addListener(object : Player.Listener {
            override fun onPlaybackStateChanged(state: Int) {
                if (state == Player.STATE_ENDED) onEnded()
            }

            override fun onIsPlayingChanged(playing: Boolean) {
                isPlaying = playing
            }
        })
        player = exo
        startTicker()
    }

    /** Exposed so a video surface can attach to the same player. */
    fun exoPlayer(): ExoPlayer? = player

    private fun startTicker() {
        ticker?.cancel()
        ticker = scope.launch {
            while (true) {
                val p = player
                if (p != null) {
                    position = p.currentPosition / 1000.0
                    val d = p.duration
                    if (d > 0) duration = d / 1000.0
                }
                delay(500)
            }
        }
    }

    fun play(video: Video, newQueue: List<Video>? = null) {
        if (newQueue != null) queue = newQueue
        if (queue.isEmpty()) queue = listOf(video)
        if (queue.none { it.id == video.id }) queue = listOf(video) + queue

        current = video
        position = 0.0
        duration = video.duration.toDouble()

        val url = video.streamUrl
        if (url == null) {
            // No hosted file. If the track has a YouTube source the player
            // screen renders the official embed instead, so this is not an
            // error — only flag it when there is nothing to play at all.
            player?.stop()
            isPlaying = false
            unavailable = if (video.sourceId.isNullOrEmpty()) video else null
            return
        }
        unavailable = null

        player?.apply {
            setMediaItem(MediaItem.fromUri(url))
            prepare()
            playWhenReady = true
        }
        isPlaying = true
    }

    fun toggle() {
        if (isPlaying) pause() else resume()
    }

    fun pause() {
        player?.pause()
        isPlaying = false
    }

    fun resume() {
        if (current == null) return
        player?.play()
        isPlaying = true
    }

    fun seekTo(seconds: Double) {
        val ms = (maxOf(0.0, seconds) * 1000).toLong()
        player?.seekTo(ms)
        position = seconds
    }

    fun seekProgress(progress: Double) {
        if (duration <= 0) return
        seekTo(progress * duration)
    }

    fun next() {
        val cur = current ?: return
        val idx = queue.indexOfFirst { it.id == cur.id }
        if (idx < 0 || queue.isEmpty()) return

        if (isShuffled && queue.size > 1) {
            var pick = idx
            while (pick == idx) pick = (queue.indices).random()
            play(queue[pick])
            return
        }

        val nextIdx = idx + 1
        when {
            nextIdx < queue.size -> play(queue[nextIdx])
            repeatMode != RepeatMode.OFF -> queue.firstOrNull()?.let { play(it) }
        }
    }

    fun previous() {
        val cur = current ?: return
        val idx = queue.indexOfFirst { it.id == cur.id }
        if (idx < 0) return
        if (position > 3) {
            seekTo(0.0)
            return
        }
        when {
            idx > 0 -> play(queue[idx - 1])
            repeatMode != RepeatMode.OFF -> queue.lastOrNull()?.let { play(it) }
            else -> seekTo(0.0)
        }
    }

    fun cycleRepeat() {
        repeatMode = when (repeatMode) {
            RepeatMode.OFF -> RepeatMode.ALL
            RepeatMode.ALL -> RepeatMode.ONE
            RepeatMode.ONE -> RepeatMode.OFF
        }
    }

    fun stop() {
        player?.stop()
        player?.clearMediaItems()
        current = null
        isPlaying = false
        position = 0.0
        duration = 0.0
    }

    private fun onEnded() {
        if (repeatMode == RepeatMode.ONE) {
            seekTo(0.0)
            resume()
        } else {
            next()
        }
    }
}
