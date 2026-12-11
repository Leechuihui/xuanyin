package com.bgcbuilding.xuanyin

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun PlayerView(onDismiss: () -> Unit) {
    val video = PlayerEngine.current
    var showQueue by remember { mutableStateOf(false) }
    var showLyrics by remember { mutableStateOf(false) }

    BoxWithConstraints(
        modifier = Modifier.fillMaxSize().background(Color.Black)
    ) {
        // Artwork takes the largest square that still leaves room for controls.
        val art = minOf(maxWidth - 40.dp, maxHeight * 0.40f)

        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 20.dp)
                .padding(bottom = 8.dp)
        ) {
            PlayerTopBar(onDismiss, onQueue = { showQueue = true }, onLyrics = { showLyrics = true })

            Spacer(Modifier.weight(0.6f))

            PlayerStage(
                video = video,
                size = art,
                modifier = Modifier.align(Alignment.CenterHorizontally)
            )

            Spacer(Modifier.weight(0.6f))

            PlayerEngine.unavailable?.let { UnavailableBanner(it) }

            TitleBlock(video)
            Timeline()
            Transport()
            ActionBar(
                onLyrics = { showLyrics = true },
                onQueue = { showQueue = true }
            )
        }
    }

    if (showQueue) QueueSheet(onDismiss = { showQueue = false })
    if (showLyrics) LyricsSheet(video, onDismiss = { showLyrics = false })
}

/**
 * Shows the video surface for hosted files, the official YouTube embed for
 * indexed tracks, and the artwork as a fallback.
 */
@Composable
private fun PlayerStage(
    video: Video?,
    size: androidx.compose.ui.unit.Dp,
    modifier: Modifier = Modifier
) {
    val sourceId = video?.sourceId
    val hasFile = video?.file != null

    when {
        hasFile && PlayerEngine.canPlay -> {
            // Hosted file: the ExoPlayer surface is rendered by the system
            // player; show the artwork as the visual anchor.
            Thumb(
                video?.thumbUrl,
                modifier = modifier.size(size),
                corner = 14.dp,
                aspect = 1f
            )
        }
        !sourceId.isNullOrEmpty() -> {
            YouTubeEmbedView(
                sourceId = sourceId,
                modifier = modifier
                    .size(size)
                    .clip(RoundedCornerShape(14.dp))
            )
        }
        else -> {
            Thumb(
                video?.thumbUrl,
                modifier = modifier.size(size),
                corner = 14.dp,
                aspect = 1f
            )
        }
    }
}

@Composable
private fun PlayerTopBar(onDismiss: () -> Unit, onQueue: () -> Unit, onLyrics: () -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(top = 8.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(
            Icons.Filled.KeyboardArrowDown, null, tint = Color.White,
            modifier = Modifier.size(30.dp).clickable { onDismiss() }
        )
        Spacer(Modifier.weight(1f))
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Text(L("player.nowPlaying"), color = YTM.textDim, fontSize = 11.sp)
            Text("玄音台", color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
        }
        Spacer(Modifier.weight(1f))
        Row {
            Icon(
                Icons.Filled.Subject, null, tint = Color.White,
                modifier = Modifier.size(22.dp).clickable { onLyrics() }
            )
            Spacer(Modifier.width(16.dp))
            Icon(
                Icons.Filled.List, null, tint = Color.White,
                modifier = Modifier.size(22.dp).clickable { onQueue() }
            )
        }
    }
}

@Composable
private fun TitleBlock(video: Video?) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(top = 16.dp, bottom = 10.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(Modifier.weight(1f)) {
            Text(
                video?.title ?: "—",
                color = Color.White,
                fontSize = 18.sp,
                fontWeight = FontWeight.Bold,
                maxLines = 2
            )
            Text(
                ContentStore.channel(video?.channelId ?: "")?.name ?: video?.uploader ?: "",
                color = YTM.textDim,
                fontSize = 13.sp,
                maxLines = 1
            )
        }
        Icon(Icons.Filled.FavoriteBorder, null, tint = Color.White, modifier = Modifier.size(22.dp))
    }
}

@Composable
private fun Timeline() {
    var scrubbing by remember { mutableStateOf(false) }
    var scrubValue by remember { mutableStateOf(0f) }

    val dur = PlayerEngine.duration
    val pos = PlayerEngine.position
    val progress = if (dur > 0) (pos / dur).toFloat() else 0f

    Column(Modifier.padding(bottom = 6.dp)) {
        Slider(
            value = if (scrubbing) scrubValue else progress.coerceIn(0f, 1f),
            onValueChange = {
                scrubbing = true
                scrubValue = it
            },
            onValueChangeFinished = {
                PlayerEngine.seekProgress(scrubValue.toDouble())
                scrubbing = false
            },
            colors = SliderDefaults.colors(
                thumbColor = YTM.violet,
                activeTrackColor = YTM.violet,
                inactiveTrackColor = YTM.surfaceHigh
            )
        )
        Row(Modifier.fillMaxWidth()) {
            val shown = if (scrubbing) scrubValue * dur else pos
            Text(timeText(shown), color = YTM.textDim, fontSize = 11.sp)
            Spacer(Modifier.weight(1f))
            Text("-" + timeText(maxOf(0.0, dur - shown)), color = YTM.textDim, fontSize = 11.sp)
        }
    }
}

@Composable
private fun Transport() {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(
            Icons.Filled.Shuffle, null,
            tint = if (PlayerEngine.isShuffled) YTM.violetBright else YTM.textDim,
            modifier = Modifier.size(20.dp).clickable { PlayerEngine.isShuffled = !PlayerEngine.isShuffled }
        )
        Spacer(Modifier.weight(1f))
        Icon(
            Icons.Filled.SkipPrevious, null, tint = Color.White,
            modifier = Modifier.size(34.dp).clickable { PlayerEngine.previous() }
        )
        Spacer(Modifier.weight(1f))
        Box(
            modifier = Modifier
                .size(64.dp)
                .clip(CircleShape)
                .background(YTM.violet)
                .clickable { PlayerEngine.toggle() },
            contentAlignment = Alignment.Center
        ) {
            Icon(
                if (PlayerEngine.isPlaying) Icons.Filled.Pause else Icons.Filled.PlayArrow,
                null, tint = Color.White, modifier = Modifier.size(32.dp)
            )
        }
        Spacer(Modifier.weight(1f))
        Icon(
            Icons.Filled.SkipNext, null, tint = Color.White,
            modifier = Modifier.size(34.dp).clickable { PlayerEngine.next() }
        )
        Spacer(Modifier.weight(1f))
        Icon(
            if (PlayerEngine.repeatMode == RepeatMode.ONE) Icons.Filled.RepeatOne else Icons.Filled.Repeat,
            null,
            tint = if (PlayerEngine.repeatMode == RepeatMode.OFF) YTM.textDim else YTM.violetBright,
            modifier = Modifier.size(20.dp).clickable { PlayerEngine.cycleRepeat() }
        )
    }
}

@Composable
private fun ActionBar(onLyrics: () -> Unit, onQueue: () -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(top = 4.dp),
        horizontalArrangement = Arrangement.SpaceEvenly
    ) {
        Icon(Icons.Filled.Subject, null, tint = YTM.textDim,
            modifier = Modifier.size(20.dp).clickable { onLyrics() })
        Icon(Icons.Filled.Comment, null, tint = YTM.textDim, modifier = Modifier.size(20.dp))
        Icon(Icons.Filled.List, null, tint = YTM.textDim,
            modifier = Modifier.size(20.dp).clickable { onQueue() })
        Icon(Icons.Filled.FavoriteBorder, null, tint = YTM.textDim, modifier = Modifier.size(20.dp))
    }
}

@Composable
private fun UnavailableBanner(video: Video) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(10.dp))
            .background(YTM.surface)
            .padding(12.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Text(L("player.noAudio"), color = YTM.violetBright, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
        Spacer(Modifier.height(4.dp))
        Text(
            L("player.noAudioHint"),
            color = YTM.textDim,
            fontSize = 11.sp,
            textAlign = TextAlign.Center
        )
    }
}

@Composable
fun QueueSheet(onDismiss: () -> Unit) {
    Column(
        Modifier.fillMaxSize().background(YTM.bg).padding(16.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(L("player.queue"), color = YTM.text, fontSize = 20.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.weight(1f))
            Icon(Icons.Filled.Close, null, tint = YTM.text,
                modifier = Modifier.size(24.dp).clickable { onDismiss() })
        }
        Spacer(Modifier.height(12.dp))
        if (PlayerEngine.queue.isEmpty()) {
            Text(L("player.queueEmpty"), color = YTM.textDim, fontSize = 14.sp)
        } else {
            LazyColumn {
                items(PlayerEngine.queue) { v ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { PlayerEngine.play(v) }
                            .padding(vertical = 8.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Thumb(v.thumbUrl, modifier = Modifier.size(48.dp), corner = 6.dp, aspect = 1f)
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(v.title, color = YTM.text, fontSize = 13.sp, maxLines = 1)
                            Text(v.uploader, color = YTM.textDim, fontSize = 11.sp, maxLines = 1)
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun LyricsSheet(video: Video?, onDismiss: () -> Unit) {
    Column(Modifier.fillMaxSize().background(YTM.bg).padding(16.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(L("player.lyrics"), color = YTM.text, fontSize = 20.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.weight(1f))
            Icon(Icons.Filled.Close, null, tint = YTM.text,
                modifier = Modifier.size(24.dp).clickable { onDismiss() })
        }
        Spacer(Modifier.height(24.dp))
        Text(video?.title ?: "", color = YTM.text, fontSize = 16.sp, fontWeight = FontWeight.SemiBold)
        Spacer(Modifier.height(16.dp))
        Text(L("player.noLyrics"), color = YTM.textDim, fontSize = 14.sp)
        Spacer(Modifier.height(6.dp))
        Text(L("player.noLyricsHint"), color = YTM.textFaint, fontSize = 12.sp)
    }
}

private fun timeText(seconds: Double): String {
    if (!seconds.isFinite() || seconds < 0) return "0:00"
    val total = seconds.toInt()
    val h = total / 3600
    val m = (total % 3600) / 60
    val s = total % 60
    return if (h > 0) String.format("%d:%02d:%02d", h, m, s) else String.format("%d:%02d", m, s)
}
