package com.bgcbuilding.xuanyin

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import java.util.Calendar

/** Membership tiers. Free streams everything with hosted audio. */
enum class MembershipTier(val titleKey: String, val priceKey: String, val rank: Int) {
    FREE("member.tier.free", "member.price.free", 0),
    PREMIUM("member.tier.premium", "member.price.premium", 1),
    LIFETIME("member.tier.lifetime", "member.price.lifetime", 2);

    val isPaid: Boolean get() = this != FREE

    companion object {
        fun fromName(name: String?): MembershipTier =
            entries.firstOrNull { it.name == name } ?: FREE
    }
}

/** What a tier is allowed to do. */
data class MembershipEntitlements(
    val lossless: Boolean,
    val offline: Boolean,
    val adFree: Boolean,
    val unlimitedSkips: Boolean,
    val lyrics: Boolean
) {
    companion object {
        fun forTier(tier: MembershipTier): MembershipEntitlements = when (tier) {
            MembershipTier.FREE -> MembershipEntitlements(
                lossless = false, offline = false, adFree = false,
                unlimitedSkips = false, lyrics = true
            )
            MembershipTier.PREMIUM, MembershipTier.LIFETIME -> MembershipEntitlements(
                lossless = true, offline = true, adFree = true,
                unlimitedSkips = true, lyrics = true
            )
        }
    }
}

/**
 * Local membership state.
 *
 * A real deployment would validate receipts against a store; this build keeps
 * the entitlement on-device so the open-source app has no billing dependency.
 */
object Membership {
    private const val PREFS = "xy_prefs"
    private const val TIER_KEY = "xy.member.tier"
    private const val EXPIRY_KEY = "xy.member.expiry"

    private var prefs: android.content.SharedPreferences? = null

    var tier: MembershipTier by mutableStateOf(MembershipTier.FREE)
        private set
    var expiresAt: Long? by mutableStateOf(null)
        private set

    fun init(context: Context) {
        prefs = context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        tier = MembershipTier.fromName(prefs?.getString(TIER_KEY, null))
        val stamp = prefs?.getLong(EXPIRY_KEY, 0L) ?: 0L
        expiresAt = if (stamp > 0L) stamp else null
    }

    val entitlements: MembershipEntitlements get() = MembershipEntitlements.forTier(tier)

    /** True when a paid tier has lapsed and should be treated as free. */
    val isActive: Boolean
        get() {
            if (!tier.isPaid) return false
            val expiry = expiresAt ?: return true
            return expiry > System.currentTimeMillis()
        }

    val effectiveTier: MembershipTier get() = if (isActive) tier else MembershipTier.FREE

    fun subscribe(newTier: MembershipTier) {
        tier = newTier
        expiresAt = when (newTier) {
            MembershipTier.FREE -> null
            MembershipTier.PREMIUM -> Calendar.getInstance().apply {
                add(Calendar.MONTH, 1)
            }.timeInMillis
            MembershipTier.LIFETIME -> null
        }
        save()
    }

    fun cancel() {
        tier = MembershipTier.FREE
        expiresAt = null
        save()
    }

    private fun save() {
        prefs?.edit()?.apply {
            putString(TIER_KEY, tier.name)
            val expiry = expiresAt
            if (expiry != null) putLong(EXPIRY_KEY, expiry) else remove(EXPIRY_KEY)
        }?.apply()
    }
}
