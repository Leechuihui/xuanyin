package com.bgcbuilding.xuanyin

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

enum class Tab(val titleKey: String, val icon: androidx.compose.ui.graphics.vector.ImageVector) {
    HOME("tab.home", Icons.Filled.Home),
    EXPLORE("tab.explore", Icons.Filled.Explore),
    LIBRARY("tab.library", Icons.Filled.LibraryMusic),
    SEARCH("tab.search", Icons.Filled.Search),
    SETTINGS("tab.settings", Icons.Filled.Settings)
}

@Composable
fun RootView(demoEmbed: Boolean = false) {
    var tab by remember { mutableStateOf(Tab.HOME) }
    var playerOpen by remember { mutableStateOf(false) }

    val openPlayer = { playerOpen = true }

    // Screenshot / UI-test hook: open the player on a YouTube-indexed track.
    LaunchedEffect(demoEmbed) {
        if (!demoEmbed) return@LaunchedEffect
        val v = ContentStore.videos.firstOrNull {
            it.file == null && !it.sourceId.isNullOrEmpty()
        } ?: return@LaunchedEffect
        PlayerEngine.play(v, listOf(v))
        playerOpen = true
    }

    Box(Modifier.fillMaxSize().background(YTM.bg)) {
        Column(Modifier.fillMaxSize()) {
            Box(Modifier.weight(1f)) {
                when (tab) {
                    Tab.HOME -> HomeView(openPlayer)
                    Tab.EXPLORE -> ExploreView(openPlayer)
                    Tab.LIBRARY -> LibraryView(openPlayer)
                    Tab.SEARCH -> SearchView(openPlayer)
                    Tab.SETTINGS -> SettingsView()
                }
            }
            MiniPlayer(onOpen = openPlayer)
            TabBar(tab) { tab = it }
        }

        // The player is an overlay, not a separate activity, so playback state
        // and the mini player stay in sync.
        AnimatedVisibility(
            visible = playerOpen,
            enter = slideInVertically { it },
            exit = slideOutVertically { it }
        ) {
            PlayerView(onDismiss = { playerOpen = false })
        }
    }

    BackHandler(enabled = playerOpen) { playerOpen = false }
}

@Composable
private fun TabBar(current: Tab, onSelect: (Tab) -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(YTM.bg)
            .height(YTM.navHeight),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Tab.entries.forEach { item ->
            val active = current == item
            Column(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
                    .clickable { if (!active) onSelect(item) },
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center
            ) {
                Icon(
                    item.icon,
                    contentDescription = L(item.titleKey),
                    tint = if (active) YTM.violetBright else YTM.textDim,
                    modifier = Modifier.size(22.dp)
                )
                Spacer(Modifier.height(3.dp))
                Text(
                    L(item.titleKey),
                    color = if (active) YTM.violetBright else YTM.textDim,
                    fontSize = 10.sp,
                    fontWeight = FontWeight.Medium
                )
            }
        }
    }
}

@Composable
private fun MiniPlayer(onOpen: () -> Unit) {
    val video = PlayerEngine.current ?: return

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(YTM.surface)
            .clickable { onOpen() }
    ) {
        // Thin progress line along the top edge.
        val progress = if (PlayerEngine.duration > 0)
            (PlayerEngine.position / PlayerEngine.duration).toFloat().coerceIn(0f, 1f) else 0f
        Box(Modifier.fillMaxWidth().height(2.dp).background(YTM.surfaceHigh)) {
            Box(
                Modifier
                    .fillMaxWidth(progress)
                    .fillMaxHeight()
                    .background(YTM.violet)
            )
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(YTM.miniHeight)
                .padding(horizontal = 12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Thumb(video.thumbUrl, modifier = Modifier.size(44.dp), corner = 6.dp, aspect = 1f)
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(video.title, color = YTM.text, fontSize = 13.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
                Text(
                    ContentStore.channel(video.channelId)?.name ?: video.uploader,
                    color = YTM.textDim, fontSize = 11.sp, maxLines = 1
                )
            }
            Icon(
                if (PlayerEngine.isPlaying) Icons.Filled.Pause else Icons.Filled.PlayArrow,
                contentDescription = L("common.play"),
                tint = YTM.text,
                modifier = Modifier
                    .size(44.dp)
                    .clickable { PlayerEngine.toggle() }
                    .padding(10.dp)
            )
            Icon(
                Icons.Filled.SkipNext,
                contentDescription = L("common.next"),
                tint = YTM.text,
                modifier = Modifier
                    .size(44.dp)
                    .clickable { PlayerEngine.next() }
                    .padding(10.dp)
            )
        }
    }
}
