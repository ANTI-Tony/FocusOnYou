//
//  User.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation

// MARK: - User Role
enum UserRole: String, Codable, CaseIterable {
    case photographer = "photographer"
    case model = "model"

    var displayName: String {
        switch self {
        case .photographer:
            return "拍照者"
        case .model:
            return "被拍者"
        }
    }

    var englishName: String {
        switch self {
        case .photographer:
            return "Photographer"
        case .model:
            return "Model"
        }
    }

    var icon: String {
        switch self {
        case .photographer:
            return "camera.fill"
        case .model:
            return "person.fill"
        }
    }

    var description: String {
        switch self {
        case .photographer:
            return "相机控制、涂鸦指导、远程快门、AI 评分反馈、姿势参考选择"
        case .model:
            return "查看实时画面、查看姿势参考、接收指导、为拍照者评分"
        }
    }
}

// MARK: - User Tier (Rank)
enum UserTier: Int, Codable, CaseIterable {
    case t1 = 1  // 快门小白
    case t2 = 2  // 构图学徒
    case t3 = 3  // 光影猎手
    case t4 = 4  // 姿势大师
    case t5 = 5  // 氛围感摄影师
    case t6 = 6  // 专业指导师
    case t7 = 7  // 宗师

    var displayName: String {
        switch self {
        case .t1: return "快门小白"
        case .t2: return "构图学徒"
        case .t3: return "光影猎手"
        case .t4: return "姿势大师"
        case .t5: return "氛围感摄影师"
        case .t6: return "专业指导师"
        case .t7: return "宗师"
        }
    }

    var englishName: String {
        switch self {
        case .t1: return "Shutter Newbie"
        case .t2: return "Composition Learner"
        case .t3: return "Light Hunter"
        case .t4: return "Pose Master"
        case .t5: return "Vibe Photographer"
        case .t6: return "Pro Coach"
        case .t7: return "Grandmaster"
        }
    }

    var minExp: Int {
        switch self {
        case .t1: return 0
        case .t2: return 500
        case .t3: return 1500
        case .t4: return 3500
        case .t5: return 6000
        case .t6: return 10000
        case .t7: return 20000
        }
    }

    var icon: String {
        switch self {
        case .t1: return "camera"
        case .t2: return "square.grid.3x3"
        case .t3: return "sun.max.fill"
        case .t4: return "figure.stand"
        case .t5: return "sparkles"
        case .t6: return "star.fill"
        case .t7: return "crown.fill"
        }
    }

    var nextTier: UserTier? {
        switch self {
        case .t1: return .t2
        case .t2: return .t3
        case .t3: return .t4
        case .t4: return .t5
        case .t5: return .t6
        case .t6: return .t7
        case .t7: return nil
        }
    }

    var expToNextTier: Int? {
        guard let next = nextTier else { return nil }
        return next.minExp - minExp
    }

    static func tier(for exp: Int) -> UserTier {
        for tier in UserTier.allCases.reversed() {
            if exp >= tier.minExp {
                return tier
            }
        }
        return .t1
    }
}

// MARK: - User Model
struct User: Codable, Identifiable, Equatable {
    let id: String
    var username: String
    var displayName: String
    var email: String?
    var avatarURL: String?
    var currentRole: UserRole
    var tier: UserTier
    var totalExp: Int
    var totalShotsAsPhotographer: Int
    var totalShotsAsModel: Int
    var streakDays: Int
    var coupleBindingId: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String = UUID().uuidString,
        username: String,
        displayName: String,
        email: String? = nil,
        avatarURL: String? = nil,
        currentRole: UserRole = .photographer,
        tier: UserTier = .t1,
        totalExp: Int = 0,
        totalShotsAsPhotographer: Int = 0,
        totalShotsAsModel: Int = 0,
        streakDays: Int = 0,
        coupleBindingId: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.email = email
        self.avatarURL = avatarURL
        self.currentRole = currentRole
        self.tier = tier
        self.totalExp = totalExp
        self.totalShotsAsPhotographer = totalShotsAsPhotographer
        self.totalShotsAsModel = totalShotsAsModel
        self.streakDays = streakDays
        self.coupleBindingId = coupleBindingId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var expProgress: Double {
        guard let expToNext = tier.expToNextTier else { return 1.0 }
        let currentTierExp = totalExp - tier.minExp
        return Double(currentTierExp) / Double(expToNext)
    }

    var expToNextTier: Int {
        guard let next = tier.nextTier else { return 0 }
        return max(0, next.minExp - totalExp)
    }
}

// MARK: - Mock User for Preview
extension User {
    static let mock = User(
        username: "demo_user",
        displayName: "演示用户",
        email: "demo@focusonyou.app",
        currentRole: .photographer,
        tier: .t2,
        totalExp: 850,
        totalShotsAsPhotographer: 35,
        totalShotsAsModel: 12,
        streakDays: 5
    )
}
