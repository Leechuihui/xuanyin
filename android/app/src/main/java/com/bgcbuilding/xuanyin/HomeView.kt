package com.bgcbuilding.xuanyin

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun HomeView(onOpenPlayer: () -> Unit) {
    val rows = remember { ContentStore.homeRows }
    var selectedCategory by remember { mutableStateOf<String?>(null) }

    val visibleRows = remember(selectedCategory) {
        val cat = selectedCategory
        if (cat == null) rows
        else {
            val list = ContentStore.videosIn(cat)
            if (list.isEmpty()) emptyList()
            else listOf((ContentStore.categories.firstOrNull { it.id == cat }?.name ?: "") to list)
        }
    }

    LazyColumn(
        modifier = Modifier.fillMaxSize().background(YTM.bg),
        contentPadding = PaddingValues(bottom = 24.dp)
    ) {
        item { HomeHeader() }
        item { CategoryChips(selectedCategory) { selectedCategory = it } }
        items(visibleRows) { row ->
            ShelfRow(row.first, row.second) { video ->
                PlayerEngine.play(video, row.second)
                onOpenPlayer()
            }
        }
    }
}

@Composable
private fun HomeHeader() {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            L("home.title"),
            color = YTM.text,
            fontSize = 26.sp,
            fontWeight = FontWeight.Bold
        )
        Spacer(Modifier.weight(1f))
        Icon(Icons.Filled.Search, null, tint = YTM.text, modifier = Modifier.size(22.dp))
        Spacer(Modifier.width(14.dp))
        Box(
            Modifier.size(30.dp).clip(CircleShape).background(YTM.surfaceHigh),
            contentAlignment = Alignment.Center
        ) {
            Icon(Icons.Filled.Person, null, tint = YTM.text, modifier = Modifier.size(18.dp))
        }
    }
}

@Composable
private fun CategoryChips(selected: String?, onSelect: (String?) -> Unit) {
    LazyRow(
        contentPadding = PaddingValues(horizontal = 16.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        item {
            Chip(L("common.all"), selected == null) { onSelect(null) }
        }
        items(ContentStore.categories) { cat ->
            Chip(cat.name, selected == cat.id) { onSelect(cat.id) }
        }
    }
}

@Composable
private fun Chip(label: String, active: Boolean, onClick: () -> Unit) {
    Text(
        text = label,
        color = if (active) YTM.onAccent else YTM.text,
        fontSize = 13.sp,
        fontWeight = FontWeight.Medium,
        modifier = Modifier
            .clip(RoundedCornerShape(50))
            .background(if (active) YTM.violet else YTM.chip)
            .clickable { onClick() }
            .padding(horizontal = 14.dp, vertical = 8.dp)
    )
}

@Composable
fun ShelfRow(title: String, videos: List<Video>, onTap: (Video) -> Unit) {
    var expanded by remember { mutableStateOf(false) }

    Column(Modifier.padding(bottom = 26.dp)) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(title, color = YTM.text, fontSize = 19.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.weight(1f))
            Row(
                modifier = Modifier
                    .clip(RoundedCornerShape(50))
                    .background(YTM.chip)
                    .clickable { expanded = !expanded }
                    .padding(horizontal = 10.dp, vertical = 6.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    if (expanded) L("common.collapse") else L("common.all"),
                    color = YTM.violetBright,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Icon(
                    if (expanded) Icons.Filled.KeyboardArrowUp else Icons.Filled.KeyboardArrowDown,
                    null,
                    tint = YTM.violetBright,
                    modifier = Modifier.size(16.dp)
                )
            }
        }

        if (expanded) {
            LazyVerticalGrid(
                columns = GridCells.Fixed(2),
                modifier = Modifier.heightIn(max = 2000.dp),
                contentPadding = PaddingValues(horizontal = 16.dp),
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                verticalArrangement = Arrangement.spacedBy(18.dp),
                userScrollEnabled = false
            ) {
                items(videos.size) { i ->
                    VideoCard(videos[i], width = null) { onTap(videos[i]) }
                }
            }
        } else {
            LazyRow(
                contentPadding = PaddingValues(horizontal = 16.dp),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                items(videos) { video ->
                    VideoCard(video, width = 168.dp) { onTap(video) }
                }
            }
        }
    }
}

@Composable
fun VideoCard(video: Video, width: androidx.compose.ui.unit.Dp?, onTap: () -> Unit) {
    Column(
        modifier = (if (width != null) Modifier.width(width) else Modifier.fillMaxWidth())
            .clickable { onTap() }
    ) {
        Box {
            Thumb(video.thumbUrl, modifier = Modifier.fillMaxWidth())
            DurationBadge(
                video.durationText,
                modifier = Modifier.align(Alignment.BottomEnd).padding(6.dp)
            )
        }
        Spacer(Modifier.height(8.dp))
        Text(
            video.title,
            color = YTM.text,
            fontSize = 13.sp,
            fontWeight = FontWeight.SemiBold,
            maxLines = 2,
            lineHeight = 17.sp
        )
        Text(
            video.uploader,
            color = YTM.textDim,
            fontSize = 12.sp,
            maxLines = 1
        )
    }
}
