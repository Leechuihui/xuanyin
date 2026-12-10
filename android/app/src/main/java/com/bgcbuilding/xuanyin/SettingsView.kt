package com.bgcbuilding.xuanyin

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.KeyboardArrowUp
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Icon
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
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
fun SettingsView() {
    var showLanguage by remember { mutableStateOf(false) }
    var mediaBase by remember { mutableStateOf(MediaConfig.base) }
    var saved by remember { mutableStateOf(false) }
    var highQuality by remember { mutableStateOf(true) }
    var background by remember { mutableStateOf(true) }
    var autoplay by remember { mutableStateOf(true) }
    var cellular by remember { mutableStateOf(false) }
    var showMembership by remember { mutableStateOf(false) }

    LazyColumn(
        modifier = Modifier.fillMaxSize().background(YTM.bg),
        contentPadding = PaddingValues(bottom = 32.dp)
    ) {
        item {
            Text(
                L("settings.title"),
                color = YTM.text,
                fontSize = 26.sp,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 14.dp)
            )
        }

        // Language
        item {
            SectionHeader(L("settings.language"))
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable { showLanguage = !showLanguage }
                    .padding(horizontal = 16.dp, vertical = 14.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(L("settings.language"), color = YTM.text, fontSize = 15.sp)
                Spacer(Modifier.weight(1f))
                Text(Localizer.selection.nativeName, color = YTM.textDim, fontSize = 14.sp)
                Spacer(Modifier.width(6.dp))
                Icon(
                    if (showLanguage) Icons.Filled.KeyboardArrowUp else Icons.Filled.KeyboardArrowDown,
                    null, tint = YTM.textDim, modifier = Modifier.size(20.dp)
                )
            }
            if (showLanguage) {
                XYLanguage.entries.forEach { lang ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                Localizer.choose(lang)
                                showLanguage = false
                            }
                            .padding(horizontal = 28.dp, vertical = 12.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(lang.nativeName, color = YTM.text, fontSize = 14.sp)
                        Spacer(Modifier.weight(1f))
                        if (Localizer.selection == lang) {
                            Icon(Icons.Filled.Check, null, tint = YTM.violetBright, modifier = Modifier.size(18.dp))
                        }
                    }
                }
            }
        }

        // Media server
        item {
            SectionHeader(L("settings.media"))
            Column(Modifier.padding(horizontal = 16.dp)) {
                Text(L("settings.mediaHint"), color = YTM.textFaint, fontSize = 12.sp, lineHeight = 17.sp)
                Spacer(Modifier.height(10.dp))
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(10.dp))
                        .background(YTM.surface)
                        .padding(horizontal = 12.dp, vertical = 12.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(Modifier.weight(1f)) {
                        if (mediaBase.isEmpty()) {
                            Text("https://media.example.com", color = YTM.textFaint, fontSize = 13.sp)
                        }
                        BasicTextField(
                            value = mediaBase,
                            onValueChange = {
                                mediaBase = it
                                saved = false
                            },
                            singleLine = true,
                            textStyle = TextStyle(color = YTM.text, fontSize = 13.sp),
                            cursorBrush = SolidColor(YTM.violetBright),
                            modifier = Modifier.fillMaxWidth()
                        )
                    }
                    Spacer(Modifier.width(10.dp))
                    Text(
                        if (saved) L("settings.mediaSaved") else L("settings.mediaSave"),
                        color = if (saved) YTM.violetBright else YTM.onAccent,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.SemiBold,
                        modifier = Modifier
                            .clip(RoundedCornerShape(50))
                            .background(if (saved) YTM.surfaceHigh else YTM.violet)
                            .clickable {
                                MediaConfig.setBase(mediaBase)
                                mediaBase = MediaConfig.base
                                saved = true
                            }
                            .padding(horizontal = 14.dp, vertical = 7.dp)
                    )
                }
            }
        }

        // Membership
        item {
            SectionHeader(L("settings.membership"))
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable { showMembership = true }
                    .padding(horizontal = 16.dp, vertical = 14.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Icon(
                    Icons.Filled.Star, null,
                    tint = YTM.violetBright,
                    modifier = Modifier.size(18.dp)
                )
                Spacer(Modifier.width(12.dp))
                Column(Modifier.weight(1f)) {
                    Text(L("settings.membership"), color = YTM.text, fontSize = 15.sp)
                    Text(
                        L(Membership.effectiveTier.titleKey),
                        color = YTM.textDim,
                        fontSize = 12.sp
                    )
                }
                if (Membership.isActive) {
                    Text(
                        L("member.active"),
                        color = YTM.violetBright,
                        fontSize = 11.sp,
                        fontWeight = FontWeight.SemiBold
                    )
                } else {
                    Text(
                        L("member.upgrade"),
                        color = YTM.onAccent,
                        fontSize = 12.sp,
                        fontWeight = FontWeight.SemiBold,
                        modifier = Modifier
                            .clip(RoundedCornerShape(50))
                            .background(YTM.violet)
                            .padding(horizontal = 12.dp, vertical = 6.dp)
                    )
                }
            }
        }

        // Playback
        item {
            SectionHeader(L("settings.playback"))
            ToggleRow(L("settings.highQuality"), highQuality) { highQuality = it }
            ToggleRow(L("settings.background"), background) { background = it }
            ToggleRow(L("settings.autoplay"), autoplay) { autoplay = it }
            ToggleRow(L("settings.cellular"), cellular) { cellular = it }
        }

        // Appearance
        item {
            SectionHeader(L("settings.appearance"))
            Row(
                modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 14.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(L("settings.themeColor"), color = YTM.text, fontSize = 15.sp)
                Spacer(Modifier.weight(1f))
                Box(
                    Modifier.size(22.dp).clip(RoundedCornerShape(50)).background(YTM.violet)
                )
                Spacer(Modifier.width(8.dp))
                Text(L("settings.themeViolet"), color = YTM.textDim, fontSize = 14.sp)
            }
        }

        // About
        item {
            SectionHeader(L("settings.about"))
            InfoRow(L("settings.version"), "1.1")
            InfoRow(L("settings.author"), "Leechuihui")
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 14.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(L("settings.website"), color = YTM.text, fontSize = 15.sp)
                Spacer(Modifier.weight(1f))
                Text("github.com/Leechuihui", color = YTM.violetBright, fontSize = 13.sp)
            }
            Text(
                L("settings.copyright"),
                color = YTM.textFaint,
                fontSize = 11.sp,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
            )
        }
    }

    if (showMembership) {
        MembershipView(onDismiss = { showMembership = false })
    }
}

@Composable
private fun SectionHeader(text: String) {
    Text(
        text,
        color = YTM.violetBright,
        fontSize = 12.sp,
        fontWeight = FontWeight.Bold,
        modifier = Modifier.padding(start = 16.dp, end = 16.dp, top = 20.dp, bottom = 6.dp)
    )
}

@Composable
private fun ToggleRow(label: String, checked: Boolean, onChange: (Boolean) -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(label, color = YTM.text, fontSize = 15.sp)
        Spacer(Modifier.weight(1f))
        Switch(
            checked = checked,
            onCheckedChange = onChange,
            colors = SwitchDefaults.colors(
                checkedThumbColor = YTM.onAccent,
                checkedTrackColor = YTM.violet,
                uncheckedThumbColor = YTM.textDim,
                uncheckedTrackColor = YTM.surfaceHigh
            )
        )
    }
}

@Composable
private fun InfoRow(label: String, value: String) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(label, color = YTM.text, fontSize = 15.sp)
        Spacer(Modifier.weight(1f))
        Text(value, color = YTM.textDim, fontSize = 14.sp)
    }
}
