package com.bgcbuilding.xuanyin

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private enum class LibFilter(val key: String) {
    PLAYLISTS("library.filter.playlists"),
    SONGS("library.filter.songs"),
    ARTISTS("library.filter.artists"),
    ALBUMS("library.filter.albums")
}

@Composable
fun LibraryView(onOpenPlayer: () -> Unit) {
    var filter by remember { mutableStateOf(LibFilter.PLAYLISTS) }

    LazyColumn(
        modifier = Modifier.fillMaxSize().background(YTM.bg),
        contentPadding = PaddingValues(bottom = 24.dp)
    ) {
        item {
            Text(
                L("library.title"),
                color = YTM.text,
                fontSize = 26.sp,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 14.dp)
            )
        }

        item {
            LazyRow(
                contentPadding = PaddingValues(horizontal = 16.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(LibFilter.entries.toList()) { f ->
                    Text(
                        L(f.key),
                        color = if (filter == f) YTM.onAccent else YTM.text,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.Medium,
                        modifier = Modifier
                            .clip(RoundedCornerShape(50))
                            .background(if (filter == f) YTM.violet else YTM.chip)
                            .clickable { filter = f }
                            .padding(horizontal = 14.dp, vertical = 8.dp)
                    )
                }
            }
            Spacer(Modifier.height(16.dp))
        }

        when (filter) {
            LibFilter.PLAYLISTS -> items(ContentStore.playlists) { p ->
                val vids = ContentStore.playlistVideos(p)
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable {
                            vids.firstOrNull()?.let {
                                PlayerEngine.play(it, vids)
                                onOpenPlayer()
                            }
                        }
                        .padding(horizontal = 16.dp, vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Thumb(vids.firstOrNull()?.thumbUrl, modifier = Modifier.size(56.dp), corner = 8.dp, aspect = 1f)
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(p.title, color = YTM.text, fontSize = 14.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
                        Text("${vids.size} 首 · ${p.desc}", color = YTM.textDim, fontSize = 12.sp, maxLines = 1)
                    }
                }
            }

            LibFilter.SONGS -> items(ContentStore.playable) { v ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable {
                            PlayerEngine.play(v, ContentStore.playable)
                            onOpenPlayer()
                        }
                        .padding(horizontal = 16.dp, vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Thumb(v.thumbUrl, modifier = Modifier.size(48.dp), corner = 6.dp, aspect = 1f)
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(v.title, color = YTM.text, fontSize = 13.sp, maxLines = 1)
                        Text(v.uploader, color = YTM.textDim, fontSize = 11.sp, maxLines = 1)
                    }
                    Text(v.durationText, color = YTM.textFaint, fontSize = 11.sp)
                }
            }

            LibFilter.ARTISTS -> items(ContentStore.channels) { ch ->
                val vids = ContentStore.videosByChannel(ch.id)
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable {
                            vids.firstOrNull()?.let {
                                PlayerEngine.play(it, vids)
                                onOpenPlayer()
                            }
                        }
                        .padding(horizontal = 16.dp, vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        Modifier.size(48.dp).clip(RoundedCornerShape(50)).background(YTM.surfaceHigh),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(ch.glyph.ifEmpty { "音" }, color = YTM.violetBright, fontSize = 18.sp)
                    }
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(ch.name, color = YTM.text, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
                        Text("${ch.videoCount} 首", color = YTM.textDim, fontSize = 12.sp)
                    }
                }
            }

            LibFilter.ALBUMS -> items(ContentStore.categories) { cat ->
                val vids = ContentStore.videosIn(cat.id)
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable {
                            vids.firstOrNull()?.let {
                                PlayerEngine.play(it, vids)
                                onOpenPlayer()
                            }
                        }
                        .padding(horizontal = 16.dp, vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Thumb(vids.firstOrNull()?.thumbUrl, modifier = Modifier.size(56.dp), corner = 8.dp, aspect = 1f)
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(cat.name, color = YTM.text, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
                        Text("${vids.size} 首", color = YTM.textDim, fontSize = 12.sp)
                    }
                }
            }
        }
    }
}
