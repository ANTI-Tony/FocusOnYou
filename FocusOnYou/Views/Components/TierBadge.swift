//
//  TierBadge.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct TierBadge: View {
    let tier: UserTier
    let size: TierBadgeSize

    enum TierBadgeSize {
        case small
        case medium
        case large

        var iconSize: CGFloat {
            switch self {
            case .small: return 24
            case .medium: return 40
            case .large: return 60
            }
        }

        var fontSize: Font {
            switch self {
            case .small: return .appCaption2
            case .medium: return .appCaption
            case .large: return .appFootnote
            }
        }
    }

    var body: some View {
        HStack(spacing: size == .small ? 4 : 8) {
            ZStack {
                Circle()
                    .fill(tierColor.opacity(0.2))
                    .frame(width: size.iconSize, height: size.iconSize)

                Image(systemName: tier.icon)
                    .font(.system(size: size.iconSize * 0.45, weight: .bold))
                    .foregroundColor(tierColor)
            }

            if size != .small {
                VStack(alignment: .leading, spacing: 2) {
                    Text(tier.displayName)
                        .font(size.fontSize)
                        .fontWeight(.semibold)
                        .foregroundColor(.appTextPrimary)

                    if size == .large {
                        Text(tier.englishName)
                            .font(.appCaption2)
                            .foregroundColor(.appTextTertiary)
                    }
                }
            }
        }
        .padding(.horizontal, size == .small ? 8 : 12)
        .padding(.vertical, size == .small ? 4 : 8)
        .background(
            Capsule()
                .fill(Color.appCard)
                .overlay(
                    Capsule()
                        .stroke(tierColor.opacity(0.3), lineWidth: 1)
                )
        )
    }

    private var tierColor: Color {
        switch tier {
        case .t1: return .tierT1
        case .t2: return .tierT2
        case .t3: return .tierT3
        case .t4: return .tierT4
        case .t5: return .tierT5
        case .t6: return .tierT6
        case .t7: return .tierT7
        }
    }
}

// MARK: - Tier Progress View
struct TierProgressView: View {
    let tier: UserTier
    let currentExp: Int
    let showDetails: Bool

    init(tier: UserTier, currentExp: Int, showDetails: Bool = true) {
        self.tier = tier
        self.currentExp = currentExp
        self.showDetails = showDetails
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Tier Badge and Exp
            HStack {
                TierBadge(tier: tier, size: .medium)

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(currentExp)")
                        .font(.appExpValue)
                        .foregroundColor(.appTextPrimary)
                    Text("经验值")
                        .font(.appCaption)
                        .foregroundColor(.appTextTertiary)
                }
            }

            if showDetails {
                // Progress Bar
                VStack(alignment: .leading, spacing: 6) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Background
                            Capsule()
                                .fill(Color.appBackgroundSecondary)
                                .frame(height: 8)

                            // Progress
                            Capsule()
                                .fill(tierGradient)
                                .frame(width: geometry.size.width * progress, height: 8)
                        }
                    }
                    .frame(height: 8)

                    // Next Tier Info
                    if let nextTier = tier.nextTier {
                        HStack {
                            Text("距离 \(nextTier.displayName)")
                                .font(.appCaption)
                                .foregroundColor(.appTextSecondary)

                            Spacer()

                            Text("\(expToNext) EXP")
                                .font(.appCaption)
                                .fontWeight(.medium)
                                .foregroundColor(.appTextSecondary)
                        }
                    } else {
                        Text("已达最高段位")
                            .font(.appCaption)
                            .foregroundColor(.tierT7)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.appCard)
        .cornerRadius(16)
    }

    private var progress: Double {
        guard let expToNext = tier.expToNextTier else { return 1.0 }
        let currentTierExp = currentExp - tier.minExp
        return min(1.0, max(0, Double(currentTierExp) / Double(expToNext)))
    }

    private var expToNext: Int {
        guard let next = tier.nextTier else { return 0 }
        return max(0, next.minExp - currentExp)
    }

    private var tierGradient: LinearGradient {
        let color = tierColor
        return LinearGradient(
            colors: [color.opacity(0.8), color],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private var tierColor: Color {
        switch tier {
        case .t1: return .tierT1
        case .t2: return .tierT2
        case .t3: return .tierT3
        case .t4: return .tierT4
        case .t5: return .tierT5
        case .t6: return .tierT6
        case .t7: return .tierT7
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        HStack(spacing: 12) {
            TierBadge(tier: .t1, size: .small)
            TierBadge(tier: .t3, size: .small)
            TierBadge(tier: .t7, size: .small)
        }

        TierBadge(tier: .t4, size: .medium)
        TierBadge(tier: .t7, size: .large)

        TierProgressView(tier: .t2, currentExp: 850)
        TierProgressView(tier: .t7, currentExp: 25000)
    }
    .padding()
    .background(Color.appBackground)
}
