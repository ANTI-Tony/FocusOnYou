//
//  AchievementService.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation
import Combine

// MARK: - Achievement Service
@MainActor
class AchievementService: ObservableObject {
    static let shared = AchievementService()

    @Published var achievements: [Achievement] = []
    @Published var categories: [AchievementCategoryInfo] = []
    @Published var unlockedCount: Int = 0
    @Published var totalCount: Int = 0
    @Published var totalExpEarned: Int = 0
    @Published var isLoading = false
    @Published var error: String?

    private let apiClient = APIClient.shared

    private init() {}

    // MARK: - Fetch All Achievements
    func fetchAchievements() async {
        isLoading = true
        error = nil

        do {
            let response: APIAchievementListResponse = try await apiClient.request(
                endpoint: .achievements,
                method: "GET"
            )
            achievements = response.achievements.map { $0.toAchievement() }
            unlockedCount = response.unlockedCount
            totalCount = response.totalCount
            totalExpEarned = response.totalExpEarned
        } catch {
            self.error = error.localizedDescription
            // Fallback to mock data
            achievements = Achievement.mockAchievements
            unlockedCount = achievements.filter { $0.isUnlocked }.count
            totalCount = achievements.count
            totalExpEarned = achievements.filter { $0.isUnlocked }.reduce(0) { $0 + $1.expReward }
        }

        isLoading = false
    }

    // MARK: - Fetch Achievements by Category
    func fetchAchievements(category: AchievementCategory) async -> [Achievement] {
        do {
            let response: APIAchievementListResponse = try await apiClient.request(
                endpoint: .achievementsByCategory(category.rawValue),
                method: "GET"
            )
            return response.achievements.map { $0.toAchievement() }
        } catch {
            // Fallback to mock data filtered by category
            return Achievement.mockAchievements(for: category)
        }
    }

    // MARK: - Fetch Categories
    func fetchCategories() async {
        do {
            let response: [APIAchievementCategoryResponse] = try await apiClient.request(
                endpoint: .achievementCategories,
                method: "GET"
            )
            categories = response.map { category in
                AchievementCategoryInfo(
                    category: AchievementCategory(from: category.code),
                    displayName: category.displayName,
                    unlockedCount: category.unlockedCount,
                    totalCount: category.totalCount
                )
            }
        } catch {
            // Generate from mock data
            categories = AchievementCategory.allCases.map { category in
                let categoryAchievements = Achievement.mockAchievements(for: category)
                return AchievementCategoryInfo(
                    category: category,
                    displayName: category.displayName,
                    unlockedCount: categoryAchievements.filter { $0.isUnlocked }.count,
                    totalCount: categoryAchievements.count
                )
            }
        }
    }

    // MARK: - Get Achievement by Code
    func getAchievement(code: String) -> Achievement? {
        achievements.first { $0.code == code }
    }

    // MARK: - Get Unlocked Achievements
    func getUnlockedAchievements() -> [Achievement] {
        achievements.filter { $0.isUnlocked }
    }

    // MARK: - Get In-Progress Achievements
    func getInProgressAchievements() -> [Achievement] {
        achievements.filter { !$0.isUnlocked && $0.progress > 0 }
    }

    // MARK: - Get Next Achievements (closest to unlock)
    func getNextAchievements(limit: Int = 3) -> [Achievement] {
        achievements
            .filter { !$0.isUnlocked }
            .sorted { $0.progressPercent > $1.progressPercent }
            .prefix(limit)
            .map { $0 }
    }

    // MARK: - Recent Unlocks
    func getRecentUnlocks(limit: Int = 5) -> [Achievement] {
        achievements
            .filter { $0.isUnlocked && $0.unlockedAt != nil }
            .sorted { ($0.unlockedAt ?? .distantPast) > ($1.unlockedAt ?? .distantPast) }
            .prefix(limit)
            .map { $0 }
    }
}

// MARK: - Supporting Types
struct AchievementCategoryInfo: Identifiable {
    let id = UUID()
    let category: AchievementCategory
    let displayName: String
    let unlockedCount: Int
    let totalCount: Int

    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(unlockedCount) / Double(totalCount)
    }
}
