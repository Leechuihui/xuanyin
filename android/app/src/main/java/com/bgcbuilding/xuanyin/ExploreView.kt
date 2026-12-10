package com.bgcbuilding.xuanyin

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun ExploreView(onOpenPlayer: () -> Unit) {
    val categories = ContentStore.categories

    LazyColumn(
        modifier = Modifier.fillMaxSize().background(YTM.bg),
        contentPadding = PaddingValues(bottom = 24.dp)
    ) {
        item {
            Text(
                L("explore.title"),
                color = YTM.text,
                fontSize = 26.sp,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 14.dp)
            )
        }

        items(categories) { cat ->
            val list = ContentStore.videosIn(cat.id)
            if (list.isNotEmpty()) {
                ShelfRow(cat.name, list.take(12)) { video ->
                    PlayerEngine.play(video, list)
                    onOpenPlayer()
                }
            }
        }

        item {
            Text(
                L("library.channels"),
                color = YTM.text,
                fontSize = 19.sp,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp)
            )
        }
        item {
            LazyRow(
                contentPadding = PaddingValues(horizontal = 16.dp),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                items(ContentStore.channels) { ch ->
                    Column(
                        modifier = Modifier
                            .width(120.dp)
                            .clip(RoundedCornerShape(12.dp))
                            .background(YTM.surface)
                            .clickable {
                                val vids = ContentStore.videosByChannel(ch.id)
                                vids.firstOrNull()?.let {
                                    PlayerEngine.play(it, vids)
                                    onOpenPlayer()
                                }
                            }
                            .padding(12.dp)
                    ) {
                        Text(ch.glyph.ifEmpty { "音" }, color = YTM.violetBright, fontSize = 24.sp)
                        Spacer(Modifier.height(8.dp))
                        Text(ch.name, color = YTM.text, fontSize = 13.sp, fontWeight = FontWeight.SemiBold, maxLines = 2)
                        Text("${ch.videoCount} 首", color = YTM.textDim, fontSize = 11.sp)
                    }
                }
            }
        }
    }
}
