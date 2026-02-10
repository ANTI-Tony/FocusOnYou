//
//  Achievement.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation

// MARK: - Achievement Category
enum AchievementCategory: String, Codable, CaseIterable {
    case shooting = "SHOOTING"
    case scoring = "SCORING"
    case social = "SOCIAL"
    case streak = "STREAK"
    case special = "SPECIAL"

    var displayName: String {
        switch self {
        case .shooting: return "拍摄"
        case .scoring: return "评分"
        case .social: return "社交"
        case .streak: return "连续"
        case .special: return "特殊"
        }
    }

    var icon: String {
        switch self {
        case .shooting: return "camera.fill"
        case .scoring: return "star.fill"
        case .social: return "person.2.fill"
        case .streak: return "flame.fill"
        case .special: return "sparkles"
        }
    }

    init(from string: String) {
        self = AchievementCategory(rawValue: string.uppercased()) ?? .shooting
    }
}

// MARK: - Achievement Model
struct Achievement: Codable, Identifiable {
    let id: String
    let code: String
    let name: String
    let nameEn: String?
    let achievementDescription: String?
    let descriptionEn: String?
    let icon: String
    let category: AchievementCategory
    let requirementValue: Int
    let expReward: Int
    var progress: Int
    var isUnlocked: Bool
    var unlockedAt: Date?

    var progressPercent: Double {
        min(Double(progress) / Double(requirementValue), 1.0)
    }

    var localizedDescription: String? {
        // Return Chinese description by default, can be enhanced for localization
        achievementDescription
    }

    init(
        id: String = UUID().uuidString,
        code: String,
        name: String,
        nameEn: String? = nil,
        achievementDescription: String? = nil,
        descriptionEn: String? = nil,
        icon: String = "star.fill",
        category: AchievementCategory = .shooting,
        requirementValue: Int = 1,
        expReward: Int = 50,
        progress: Int = 0,
        isUnlocked: Bool = false,
        unlockedAt: Date? = nil
    ) {
        self.id = id
        self.code = code
        self.name = name
        self.nameEn = nameEn
        self.achievementDescription = achievementDescription
        self.descriptionEn = descriptionEn
        self.icon = icon
        self.category = category
        self.requirementValue = requirementValue
        self.expReward = expReward
        self.progress = progress
        self.isUnlocked = isUnlocked
        self.unlockedAt = unlockedAt
    }
}

// MARK: - Mock Achievements
extension Achievement {
    static let mockAchievements: [Achievement] = [
        // Shooting
        Achievement(code: "FIRST_SHOT", name: "第一张照片", nameEn: "First Shot", achievementDescription: "完成你的第一次拍摄", icon: "camera.fill", category: .shooting, requirementValue: 1, expReward: 50, progress: 1, isUnlocked: true, unlockedAt: Date()),
        Achievement(code: "SHOTS_10", name: "初露锋芒", nameEn: "Getting Started", achievementDescription: "累计拍摄10张照片", icon: "camera.badge.ellipsis", category: .shooting, requirementValue: 10, expReward: 100, progress: 5, isUnlocked: false),
        Achievement(code: "SHOTS_50", name: "小有成就", nameEn: "Making Progress", achievementDescription: "累计拍摄50张照片", icon: "camera.on.rectangle", category: .shooting, requirementValue: 50, expReward: 200, progress: 5, isUnlocked: false),
        Achievement(code: "SHOTS_100", name: "百发百中", nameEn: "Centurion", achievementDescription: "累计拍摄100张照片", icon: "camera.macro", category: .shooting, requirementValue: 100, expReward: 500, progress: 5, isUnlocked: false),

        // Scoring
        Achievement(code: "SCORE_80", name: "良好表现", nameEn: "Good Performance", achievementDescription: "单张照片获得80分以上", icon: "hand.thumbsup.fill", category: .scoring, requirementValue: 1, expReward: 100, progress: 1, isUnlocked: true, unlockedAt: Date()),
        Achievement(code: "SCORE_90", name: "出色发挥", nameEn: "Excellent Work", achievementDescription: "单张照片获得90分以上", icon: "star.fill", category: .scoring, requirementValue: 1, expReward: 200, progress: 0, isUnlocked: false),
        Achievement(code: "PERFECT_100", name: "完美一击", nameEn: "Perfect Shot", achievementDescription: "单张照片获得满分100分", icon: "crown.fill", category: .scoring, requirementValue: 1, expReward: 1000, progress: 0, isUnlocked: false),

        // Social
        Achievement(code: "FIRST_COUPLE", name: "甜蜜绑定", nameEn: "Sweet Bond", achievementDescription: "首次与伴侣绑定", icon: "heart.fill", category: .social, requirementValue: 1, expReward: 100, progress: 0, isUnlocked: false),
        Achievement(code: "FAMILY_CREATED", name: "家庭创建者", nameEn: "Family Creator", achievementDescription: "创建家庭群组", icon: "house.fill", category: .social, requirementValue: 1, expReward: 150, progress: 0, isUnlocked: false),

        // Streak
        Achievement(code: "STREAK_3", name: "小试牛刀", nameEn: "Getting Hooked", achievementDescription: "连续3天拍摄", icon: "flame", category: .streak, requirementValue: 3, expReward: 100, progress: 2, isUnlocked: false),
        Achievement(code: "STREAK_7", name: "一周坚持", nameEn: "One Week Streak", achievementDescription: "连续7天拍摄", icon: "flame.fill", category: .streak, requirementValue: 7, expReward: 300, progress: 2, isUnlocked: false),
        Achievement(code: "STREAK_30", name: "月度达人", nameEn: "Monthly Master", achievementDescription: "连续30天拍摄", icon: "calendar.badge.checkmark", category: .streak, requirementValue: 30, expReward: 1000, progress: 2, isUnlocked: false),

        // Special
        Achievement(code: "EARLY_BIRD", name: "早起的鸟儿", nameEn: "Early Bird", achievementDescription: "在早上6点前完成一次拍摄", icon: "sunrise.fill", category: .special, requirementValue: 1, expReward: 150, progress: 0, isUnlocked: false),
        Achievement(code: "NIGHT_OWL", name: "夜猫子", nameEn: "Night Owl", achievementDescription: "在凌晨完成一次拍摄", icon: "moon.stars.fill", category: .special, requirementValue: 1, expReward: 150, progress: 0, isUnlocked: false),
    ]

    static func mockAchievements(for category: AchievementCategory) -> [Achievement] {
        mockAchievements.filter { $0.category == category }
    }
}

// MARK: - API Extension
extension APIAchievementResponse {
    func toAchievement() -> Achievement {
        Achievement(
            id: id,
            code: code,
            name: name,
            nameEn: nameEn,
            achievementDescription: description,
            descriptionEn: descriptionEn,
            icon: icon,
            category: AchievementCategory(from: category),
            requirementValue: requirementValue,
            expReward: expReward,
            progress: progress,
            isUnlocked: isUnlocked,
            unlockedAt: unlockedAt != nil ? ISO8601DateFormatter().date(from: unlockedAt!) : nil
        )
    }
}
