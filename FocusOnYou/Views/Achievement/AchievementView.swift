//
//  AchievementView.swift
//  FocusOnYou
//
//  Achievement badges and milestones
//

import SwiftUI

struct AchievementView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var service = AchievementService.shared
    @State private var selectedCategory: AchievementCategory? = nil

    var filteredAchievements: [Achievement] {
        if let category = selectedCategory {
            return service.achievements.filter { $0.category == category }
        }
        return service.achievements
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Stats Header
                    statsHeader

                    // Category Filter
                    categoryFilter

                    // Achievements List
                    if service.isLoading {
                        Spacer()
                        ProgressView()
                            .tint(.appAccent)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredAchievements) { achievement in
                                    AchievementCard(achievement: achievement)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 40)
                        }
                    }
                }
            }
            .navigationTitle("成就徽章")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.appTextPrimary)
                    }
                }
            }
            .task {
                await service.fetchAchievements()
                await service.fetchCategories()
            }
        }
    }

    // MARK: - Stats Header
    private var statsHeader: some View {
        HStack(spacing: 0) {
            StatBlock(value: "\(service.unlockedCount)", label: "已解锁")

            Divider()
                .frame(height: 40)
                .background(Color.appTextTertiary)

            StatBlock(value: "\(service.totalCount)", label: "全部")

            Divider()
                .frame(height: 40)
                .background(Color.appTextTertiary)

            let percent = service.totalCount > 0 ? Int(Double(service.unlockedCount) / Double(service.totalCount) * 100) : 0
            StatBlock(value: "\(percent)%", label: "完成度")
        }
        .padding(.vertical, 20)
        .background(Color.appCard)
        .cornerRadius(16)
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    // MARK: - Category Filter
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                CategoryPill(
                    title: "全部",
                    icon: "square.grid.2x2",
                    color: .appAccent,
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }

                ForEach(AchievementCategory.allCases, id: \.self) { category in
                    CategoryPill(
                        title: category.displayName,
                        icon: category.icon,
                        color: categoryColor(for: category),
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }

    private func categoryColor(for category: AchievementCategory) -> Color {
        switch category {
        case .shooting: return .appAccent
        case .scoring: return .tierT7
        case .social: return .modelRole
        case .streak: return .appWarning
        case .special: return .appSecondary
        }
    }
}

// MARK: - Stat Block
struct StatBlock: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)

            Text(label)
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Category Pill
struct CategoryPill: View {
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(.appCaption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : color)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? color : color.opacity(0.15))
            .cornerRadius(20)
        }
    }
}

// MARK: - Achievement Card
struct AchievementCard: View {
    let achievement: Achievement

    var categoryColor: Color {
        switch achievement.category {
        case .shooting: return .appAccent
        case .scoring: return .tierT7
        case .social: return .modelRole
        case .streak: return .appWarning
        case .special: return .appSecondary
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? categoryColor : Color.appBackgroundTertiary)
                    .frame(width: 56, height: 56)

                Image(systemName: achievement.icon)
                    .font(.system(size: 24))
                    .foregroundColor(achievement.isUnlocked ? .white : .appTextTertiary)
            }

            // Info
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(achievement.name)
                        .font(.appHeadline)
                        .foregroundColor(achievement.isUnlocked ? .appTextPrimary : .appTextSecondary)

                    if achievement.isUnlocked {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.appSuccess)
                    }
                }

                Text(achievement.achievementDescription ?? "")
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)

                if !achievement.isUnlocked {
                    // Progress bar
                    HStack(spacing: 8) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.appBackgroundTertiary)
                                    .frame(height: 6)

                                Capsule()
                                    .fill(categoryColor)
                                    .frame(width: geo.size.width * achievement.progressPercent, height: 6)
                            }
                        }
                        .frame(height: 6)

                        Text("\(achievement.progress)/\(achievement.requirementValue)")
                            .font(.appCaption2)
                            .foregroundColor(.appTextTertiary)
                    }
                }
            }

            Spacer()

            // Reward
            VStack(spacing: 2) {
                Text("+\(achievement.expReward)")
                    .font(.appCaption)
                    .fontWeight(.bold)
                    .foregroundColor(achievement.isUnlocked ? .appSuccess : .appTextTertiary)

                Text("EXP")
                    .font(.appCaption2)
                    .foregroundColor(.appTextTertiary)
            }
        }
        .padding(16)
        .background(Color.appCard)
        .cornerRadius(16)
        .opacity(achievement.isUnlocked ? 1.0 : 0.7)
    }
}

#Preview {
    AchievementView()
}
