package com.bgcbuilding.xuanyin

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/** Music membership screen: current plan, perks and upgrade options. */
@Composable
fun MembershipView(onDismiss: () -> Unit) {
    val activeTier = Membership.effectiveTier
    var confirmCancel by remember { mutableStateOf(false) }

    Column(
        Modifier.fillMaxSize().background(YTM.bg)
    ) {
        // Top bar
        Row(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                L("member.title"),
                color = YTM.text,
                fontSize = 20.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(Modifier.weight(1f))
            Text(
                L("common.done"),
                color = YTM.text,
                fontSize = 14.sp,
                modifier = Modifier.clickable { onDismiss() }
            )
        }

        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp)
                .padding(bottom = 40.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // Hero
            Spacer(Modifier.height(8.dp))
            Box(
                modifier = Modifier
                    .size(76.dp)
                    .clip(CircleShape)
                    .background(
                        Brush.linearGradient(listOf(YTM.violet, YTM.violetDeep))
                    ),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    Icons.Filled.Star, null,
                    tint = androidx.compose.ui.graphics.Color.White,
                    modifier = Modifier.size(34.dp)
                )
            }
            Spacer(Modifier.height(12.dp))
            Text(
                L("member.title"),
                color = YTM.text,
                fontSize = 24.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(Modifier.height(6.dp))
            Text(
                L("member.subtitle"),
                color = YTM.textDim,
                fontSize = 13.sp,
                textAlign = TextAlign.Center
            )

            Spacer(Modifier.height(18.dp))

            // Active plan card
            if (Membership.isActive) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(14.dp))
                        .background(YTM.surface)
                        .padding(16.dp)
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            Icons.Filled.CheckCircle, null,
                            tint = YTM.violetBright,
                            modifier = Modifier.size(15.dp)
                        )
                        Spacer(Modifier.width(6.dp))
                        Text(
                            L("member.active"),
                            color = YTM.violetBright,
                            fontSize = 13.sp,
                            fontWeight = FontWeight.SemiBold
                        )
                    }
                    Spacer(Modifier.height(6.dp))
                    Text(
                        L(activeTier.titleKey),
                        color = YTM.text,
                        fontSize = 19.sp,
                        fontWeight = FontWeight.Bold
                    )
                    Membership.expiresAt?.let { stamp ->
                        Spacer(Modifier.height(4.dp))
                        Text(
                            "${L("member.expires")} ${dateText(stamp)}",
                            color = YTM.textDim,
                            fontSize = 12.sp
                        )
                    }
                }
                Spacer(Modifier.height(18.dp))
            }

            // Perks
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(14.dp))
                    .background(YTM.surface)
            ) {
                PerkRow("waveform", L("member.perk.lossless"), activeTier.rank >= 1)
                Divider()
                PerkRow("download", L("member.perk.offline"), activeTier.rank >= 1)
                Divider()
                PerkRow("block", L("member.perk.adFree"), activeTier.rank >= 1)
                Divider()
                PerkRow("skip", L("member.perk.skips"), activeTier.rank >= 1)
                Divider()
                PerkRow("lyrics", L("member.perk.lyrics"), true)
            }

            Spacer(Modifier.height(18.dp))

            // Plans
            MembershipTier.entries.forEach { tier ->
                PlanCard(tier, activeTier == tier) { Membership.subscribe(tier) }
                Spacer(Modifier.height(10.dp))
            }

            // Cancel
            if (Membership.isActive) {
                Spacer(Modifier.height(4.dp))
                Text(
                    L("member.cancel"),
                    color = androidx.compose.ui.graphics.Color(0xFFE53935),
                    fontSize = 14.sp,
                    fontWeight = FontWeight.SemiBold,
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(12.dp))
                        .background(YTM.surface)
                        .clickable { confirmCancel = true }
                        .padding(vertical = 14.dp),
                    textAlign = TextAlign.Center
                )
            }

            Spacer(Modifier.height(12.dp))
            Text(
                L("member.lockedHint"),
                color = YTM.textFaint,
                fontSize = 11.sp,
                textAlign = TextAlign.Center
            )
        }
    }

    if (confirmCancel) {
        ConfirmDialog(
            message = L("member.cancelConfirm"),
            confirmLabel = L("member.cancel"),
            onConfirm = {
                Membership.cancel()
                confirmCancel = false
            },
            onDismiss = { confirmCancel = false }
        )
    }
}

@Composable
private fun PerkRow(icon: String, label: String, unlocked: Boolean) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp).height(48.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(
            iconFor(icon), null,
            tint = if (unlocked) YTM.violetBright else YTM.textFaint,
            modifier = Modifier.size(18.dp)
        )
        Spacer(Modifier.width(12.dp))
        Text(
            label,
            color = if (unlocked) YTM.text else YTM.textDim,
            fontSize = 14.sp
        )
        Spacer(Modifier.weight(1f))
        Icon(
            if (unlocked) Icons.Filled.CheckCircle else Icons.Filled.Lock, null,
            tint = if (unlocked) YTM.violetBright else YTM.textFaint,
            modifier = Modifier.size(15.dp)
        )
    }
}

@Composable
private fun PlanCard(tier: MembershipTier, isCurrent: Boolean, onSelect: () -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(12.dp))
            .background(YTM.surface)
            .clickable(enabled = !isCurrent) { onSelect() }
            .padding(14.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(Modifier.weight(1f)) {
            Text(
                L(tier.titleKey),
                color = YTM.text,
                fontSize = 15.sp,
                fontWeight = FontWeight.SemiBold
            )
            Spacer(Modifier.height(3.dp))
            Text(L(tier.priceKey), color = YTM.textDim, fontSize = 12.sp)
        }
        if (isCurrent) {
            Text(
                L("member.current"),
                color = YTM.violetBright,
                fontSize = 12.sp,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier
                    .clip(RoundedCornerShape(50))
                    .background(YTM.chip)
                    .padding(horizontal = 10.dp, vertical = 6.dp)
            )
        } else {
            Text(
                L("member.subscribe"),
                color = YTM.onAccent,
                fontSize = 12.sp,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier
                    .clip(RoundedCornerShape(50))
                    .background(YTM.violet)
                    .padding(horizontal = 14.dp, vertical = 6.dp)
            )
        }
    }
}

@Composable
private fun Divider() {
    Box(
        Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp)
            .height(1.dp)
            .background(YTM.divider)
    )
}

@Composable
private fun ConfirmDialog(
    message: String,
    confirmLabel: String,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit
) {
    androidx.compose.material3.AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(L("member.title"), color = YTM.text) },
        text = { Text(message, color = YTM.textDim) },
        confirmButton = {
            Text(
                confirmLabel,
                color = androidx.compose.ui.graphics.Color(0xFFE53935),
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier.clickable { onConfirm() }.padding(8.dp)
            )
        },
        dismissButton = {
            Text(
                L("common.cancel"),
                color = YTM.textDim,
                modifier = Modifier.clickable { onDismiss() }.padding(8.dp)
            )
        },
        containerColor = YTM.surface
    )
}

private fun iconFor(name: String) = when (name) {
    "waveform" -> Icons.Filled.GraphicEq
    "download" -> Icons.Filled.Download
    "block" -> Icons.Filled.Block
    "skip" -> Icons.Filled.SkipNext
    else -> Icons.Filled.Subject
}

private fun dateText(stamp: Long): String =
    SimpleDateFormat("yyyy-MM-dd", Locale.getDefault()).format(Date(stamp))
