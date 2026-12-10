package com.bgcbuilding.xuanyin

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun SearchView(onOpenPlayer: () -> Unit) {
    var query by remember { mutableStateOf("") }

    val results = remember(query) {
        val q = query.trim()
        if (q.isEmpty()) emptyList()
        else ContentStore.videos.filter {
            it.title.contains(q, ignoreCase = true) ||
                it.uploader.contains(q, ignoreCase = true) ||
                it.tags.any { tag -> tag.contains(q, ignoreCase = true) }
        }
    }

    Column(Modifier.fillMaxSize().background(YTM.bg)) {
        Text(
            L("search.title"),
            color = YTM.text,
            fontSize = 26.sp,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(horizontal = 16.dp, vertical = 14.dp)
        )

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp)
                .clip(RoundedCornerShape(50))
                .background(YTM.surface)
                .padding(horizontal = 14.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(Icons.Filled.Search, null, tint = YTM.textDim, modifier = Modifier.size(20.dp))
            Spacer(Modifier.width(10.dp))
            Box(Modifier.weight(1f)) {
                if (query.isEmpty()) {
                    Text(L("search.placeholder"), color = YTM.textFaint, fontSize = 14.sp)
                }
                BasicTextField(
                    value = query,
                    onValueChange = { query = it },
                    singleLine = true,
                    textStyle = TextStyle(color = YTM.text, fontSize = 14.sp),
                    cursorBrush = SolidColor(YTM.violetBright),
                    modifier = Modifier.fillMaxWidth()
                )
            }
            if (query.isNotEmpty()) {
                Icon(
                    Icons.Filled.Close, null, tint = YTM.textDim,
                    modifier = Modifier.size(18.dp).clickable { query = "" }
                )
            }
        }

        Spacer(Modifier.height(12.dp))

        if (query.isBlank()) {
            Text(
                L("search.browse"),
                color = YTM.textDim,
                fontSize = 13.sp,
                modifier = Modifier.padding(horizontal = 16.dp)
            )
        } else if (results.isEmpty()) {
            Text(
                L("search.empty"),
                color = YTM.textDim,
                fontSize = 14.sp,
                modifier = Modifier.padding(horizontal = 16.dp)
            )
        } else {
            LazyColumn(contentPadding = PaddingValues(bottom = 24.dp)) {
                items(results) { v ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                PlayerEngine.play(v, results)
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
            }
        }
    }
}
