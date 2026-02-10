//
//  LeaderboardDetailView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

// MARK: - Leaderboard Type
enum LeaderboardType: String, CaseIterable {
    case global = "global"
    case couple = "couple"
    case family = "family"

    var displayName: String {
        switch self {
        case .global: return "全局榜"
        case .couple: return "情侣榜"
        case .family: return "亲友圈"
        }
    }

    var icon: String {
        switch self {
        case .global: return "globe"
        case .couple: return "heart.fill"
        case .family: return "person.3.fill"
        }
    }
}

// MARK: - Leaderboard Entry
struct LeaderboardEntry: Identifiable {
    let id = UUID()
    let rank: Int
    let userId: String
    let name: String
    let avatarURL: String?
    let tier: UserTier
    let exp: Int
    var isCurrentUser: Bool

    init(rank: Int, userId: String = "", name: String, avatarURL: String?, tier: UserTier, exp: Int, isCurrentUser: Bool) {
        self.rank = rank
        self.userId = userId
        self.name = name
        self.avatarURL = avatarURL
        self.tier = tier
        self.exp = exp
        self.isCurrentUser = isCurrentUser
    }

    static let mockEntries: [LeaderboardEntry] = [
        LeaderboardEntry(rank: 1, userId: "1", name: "摄影大师", avatarURL: nil, tier: .t7, exp: 25680, isCurrentUser: false),
        LeaderboardEntry(rank: 2, userId: "2", name: "光影猎人", avatarURL: nil, tier: .t6, exp: 18920, isCurrentUser: false),
        LeaderboardEntry(rank: 3, userId: "3", name: "氛围感达人", avatarURL: nil, tier: .t6, exp: 15340, isCurrentUser: false),
        LeaderboardEntry(rank: 4, userId: "4", name: "构图高手", avatarURL: nil, tier: .t5, exp: 9850, isCurrentUser: false),
        LeaderboardEntry(rank: 5, userId: "5", name: "你", avatarURL: nil, tier: .t2, exp: 850, isCurrentUser: true),
        LeaderboardEntry(rank: 6, userId: "6", name: "小白摄影师", avatarURL: nil, tier: .t2, exp: 720, isCurrentUser: false),
        LeaderboardEntry(rank: 7, userId: "7", name: "初学者", avatarURL: nil, tier: .t1, exp: 380, isCurrentUser: false),
    ]
}

struct LeaderboardDetailView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var rankService = RankService.shared
    @State private var selectedType: LeaderboardType = .global
    @State private var timeFilter: TimeFilter = .weekly

    enum TimeFilter: String, CaseIterable {
        case weekly = "本周"
        case monthly = "本月"
        case allTime = "全部"
    }

    var entries: [LeaderboardEntry] {
        var list = rankService.getEntries(for: selectedType)
        // Mark current user
        if let userId = appState.currentUser?.id {
            list = list.map { entry in
                var updated = entry
                updated.isCurrentUser = entry.userId == userId
                return updated
            }
        }
        return list
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                header

                // Type Picker
                typePicker

                // Top 3 Podium
                if rankService.isLoading {
                    Spacer()
                    ProgressView()
                        .tint(.appAccent)
                    Spacer()
                } else {
                    podiumView

                    // List
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 2) {
                            ForEach(Array(entries.dropFirst(3).enumerated()), id: \.element.id) { _, entry in
                                LeaderboardRow(entry: entry)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .task {
            await rankService.fetchLeaderboard(type: selectedType)
        }
        .onChange(of: selectedType) { _, newType in
            Task {
                await rankService.fetchLeaderboard(type: newType)
            }
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            Text("排行榜")
                .font(.appLargeTitle)
                .foregroundColor(.appTextPrimary)

            Spacer()

            // Time Filter
            Menu {
                Button("本周") {}
                Button("本月") {}
                Button("全部") {}
            } label: {
                HStack(spacing: 4) {
                    Text("本周")
                        .font(.appSubheadline)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12))
                }
                .foregroundColor(.appTextSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.appCard)
                .cornerRadius(8)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
    }

    // MARK: - Type Picker
    private var typePicker: some View {
        HStack(spacing: 12) {
            ForEach(LeaderboardType.allCases, id: \.self) { type in
                LeaderboardTypeButton(
                    type: type,
                    isSelected: selectedType == type
                ) {
                    withAnimation { selectedType = type }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    // MARK: - Podium View
    private var podiumView: some View {
        HStack(alignment: .bottom, spacing: 12) {
            if entries.count >= 3 {
                // 2nd Place
                PodiumItem(entry: entries[1], rank: 2, height: 100)

                // 1st Place
                PodiumItem(entry: entries[0], rank: 1, height: 140)

                // 3rd Place
                PodiumItem(entry: entries[2], rank: 3, height: 80)
            }
        }
        .padding(.horizontal, 40)
        .padding(.bottom, 24)
    }
}

// MARK: - Leaderboard Type Button
struct LeaderboardTypeButton: View {
    let type: LeaderboardType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: type.icon)
                    .font(.system(size: 14))
                Text(type.displayName)
                    .font(.appCaption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : .appTextSecondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color.appAccent : Color.appCard)
            .cornerRadius(20)
        }
    }
}

// MARK: - Podium Item
struct PodiumItem: View {
    let entry: LeaderboardEntry
    let rank: Int
    let height: CGFloat

    var body: some View {
        VStack(spacing: 8) {
            // Avatar
            ZStack {
                Circle()
                    .fill(rankGradient)
                    .frame(width: rank == 1 ? 72 : 56, height: rank == 1 ? 72 : 56)

                Text(String(entry.name.prefix(1)))
                    .font(.system(size: rank == 1 ? 28 : 22, weight: .bold))
                    .foregroundColor(.white)

                // Crown for 1st place
                if rank == 1 {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.tierT7)
                        .font(.system(size: 20))
                        .offset(y: -44)
                }
            }

            // Name
            Text(entry.name)
                .font(.appCaption)
                .fontWeight(.medium)
                .foregroundColor(.appTextPrimary)
                .lineLimit(1)

            // Exp
            Text("\(entry.exp) EXP")
                .font(.appCaption2)
                .foregroundColor(.appTextSecondary)

            // Podium
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(rankGradient.opacity(0.3))

                Text("\(rank)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(rankColor)
            }
            .frame(height: height)
        }
        .frame(maxWidth: .infinity)
    }

    private var rankColor: Color {
        switch rank {
        case 1: return .tierT7
        case 2: return Color(hex: "C0C0C0")
        case 3: return Color(hex: "CD7F32")
        default: return .appTextSecondary
        }
    }

    private var rankGradient: LinearGradient {
        switch rank {
        case 1: return LinearGradient(colors: [Color(hex: "FFD700"), Color(hex: "FFA500")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 2: return LinearGradient(colors: [Color(hex: "E8E8E8"), Color(hex: "C0C0C0")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 3: return LinearGradient(colors: [Color(hex: "CD7F32"), Color(hex: "8B4513")], startPoint: .topLeading, endPoint: .bottomTrailing)
        default: return LinearGradient(colors: [.appBackgroundTertiary], startPoint: .top, endPoint: .bottom)
        }
    }
}

// MARK: - Leaderboard Row
struct LeaderboardRow: View {
    let entry: LeaderboardEntry

    var body: some View {
        HStack(spacing: 16) {
            // Rank
            Text("\(entry.rank)")
                .font(.appHeadline)
                .foregroundColor(.appTextSecondary)
                .frame(width: 32)

            // Avatar
            Circle()
                .fill(entry.isCurrentUser ? Color.appAccent : Color.appBackgroundTertiary)
                .frame(width: 44, height: 44)
                .overlay(
                    Text(String(entry.name.prefix(1)))
                        .font(.appSubheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(entry.isCurrentUser ? .white : .appTextSecondary)
                )

            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(entry.name)
                        .font(.appSubheadline)
                        .fontWeight(.medium)
                        .foregroundColor(entry.isCurrentUser ? .appAccent : .appTextPrimary)

                    if entry.isCurrentUser {
                        Text("(你)")
                            .font(.appCaption)
                            .foregroundColor(.appAccent)
                    }
                }

                TierBadge(tier: entry.tier, size: .small)
            }

            Spacer()

            // Exp
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(entry.exp)")
                    .font(.appHeadline)
                    .foregroundColor(.appTextPrimary)

                Text("EXP")
                    .font(.appCaption2)
                    .foregroundColor(.appTextTertiary)
            }
        }
        .padding(16)
        .background(entry.isCurrentUser ? Color.appAccent.opacity(0.1) : Color.appCard)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(entry.isCurrentUser ? Color.appAccent : .clear, lineWidth: 1)
        )
    }
}

#Preview {
    LeaderboardDetailView()
        .environmentObject(AppState())
}
