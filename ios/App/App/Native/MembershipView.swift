import SwiftUI

/// Music membership screen: current plan, perks and upgrade options.
struct MembershipView: View {
    @ObservedObject private var member = Membership.shared
    @Environment(\.dismiss) private var dismiss
    @State private var confirmCancel = false

    private var activeTier: MembershipTier { member.effectiveTier }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    hero
                    if member.isActive { activeCard }
                    perks
                    plans
                    if member.isActive { cancelButton }
                    disclaimer
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(YTM.bg)
            .navigationTitle(L("member.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done")) { dismiss() }.foregroundStyle(YTM.text)
                }
            }
            .confirmationDialog(
                L("member.cancelConfirm"),
                isPresented: $confirmCancel,
                titleVisibility: .visible
            ) {
                Button(L("member.cancel"), role: .destructive) { member.cancel() }
                Button(L("common.cancel"), role: .cancel) {}
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [YTM.violet, YTM.violetDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 76, height: 76)
                    .shadow(color: YTM.violet.opacity(0.6), radius: 18)
                Image(systemName: "crown.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .padding(.top, 12)

            Text(L("member.title"))
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(YTM.text)

            Text(L("member.subtitle"))
                .font(.system(size: 13))
                .foregroundStyle(YTM.textDim)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
        }
    }

    // MARK: - Active plan

    private var activeCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 14))
                Text(L("member.active"))
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(YTM.violetBright)

            Text(L(activeTier.titleKey))
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(YTM.text)

            if let expires = member.expiresAt {
                Text("\(L("member.expires")) \(Self.dateText(expires))")
                    .font(.system(size: 12))
                    .foregroundStyle(YTM.textDim)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(YTM.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(YTM.violet.opacity(0.5), lineWidth: 1)
        )
    }

    // MARK: - Perks

    private var perks: some View {
        VStack(spacing: 0) {
            perkRow("waveform", L("member.perk.lossless"), activeTier.rank >= 1)
            Divider().overlay(YTM.divider)
            perkRow("arrow.down.circle", L("member.perk.offline"), activeTier.rank >= 1)
            Divider().overlay(YTM.divider)
            perkRow("hand.raised.slash", L("member.perk.adFree"), activeTier.rank >= 1)
            Divider().overlay(YTM.divider)
            perkRow("forward.end", L("member.perk.skips"), activeTier.rank >= 1)
            Divider().overlay(YTM.divider)
            perkRow("text.alignleft", L("member.perk.lyrics"), true)
        }
        .background(YTM.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func perkRow(_ icon: String, _ label: String, _ unlocked: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(unlocked ? YTM.violetBright : YTM.textFaint)
                .frame(width: 24)
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(unlocked ? YTM.text : YTM.textDim)
            Spacer(minLength: 0)
            Image(systemName: unlocked ? "checkmark.circle.fill" : "lock.fill")
                .font(.system(size: 14))
                .foregroundStyle(unlocked ? YTM.violetBright : YTM.textFaint)
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
    }

    // MARK: - Plans

    private var plans: some View {
        VStack(spacing: 10) {
            ForEach(MembershipTier.allCases) { tier in
                planCard(tier)
            }
        }
    }

    private func planCard(_ tier: MembershipTier) -> some View {
        let isCurrent = activeTier == tier
        return Button {
            guard !isCurrent else { return }
            member.subscribe(tier)
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(L(tier.titleKey))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(YTM.text)
                    Text(L(tier.priceKey))
                        .font(.system(size: 12))
                        .foregroundStyle(YTM.textDim)
                }
                Spacer(minLength: 0)
                if isCurrent {
                    Text(L("member.current"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(YTM.violetBright)
                        .padding(.horizontal, 10)
                        .frame(height: 28)
                        .background(YTM.chip, in: Capsule())
                } else {
                    Text(L("member.subscribe"))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(YTM.onAccent)
                        .padding(.horizontal, 14)
                        .frame(height: 28)
                        .background(YTM.violet, in: Capsule())
                }
            }
            .padding(14)
            .background(YTM.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        isCurrent ? YTM.violet.opacity(0.6) : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Cancel

    private var cancelButton: some View {
        Button { confirmCancel = true } label: {
            Text(L("member.cancel"))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(YTM.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var disclaimer: some View {
        Text(L("member.lockedHint"))
            .font(.system(size: 11))
            .foregroundStyle(YTM.textFaint)
            .multilineTextAlignment(.center)
            .padding(.top, 4)
    }

    private static func dateText(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f.string(from: date)
    }
}
