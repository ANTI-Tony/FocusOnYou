//
//  APIDTOs.swift
//  FocusOnYou
//
//  Data Transfer Objects for API communication
//

import Foundation

// MARK: - Auth DTOs
struct AppleLoginRequest: Codable {
    let idToken: String
    let authorizationCode: String
    let fullName: String?
    let email: String?
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct RegisterRequest: Codable {
    let email: String
    let password: String
    let nickname: String
}

struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let user: UserResponse
}

struct RefreshTokenRequest: Codable {
    let refreshToken: String
}

// MARK: - User DTOs
struct UserResponse: Codable {
    let id: Int64
    let uuid: String
    let email: String?
    let nickname: String
    let avatarUrl: String?
    let currentRole: String
    let tierLevel: Int
    let tierName: String?
    let experience: Int
    let photosTaken: Int
    let totalScore: Double
    let expToNextLevel: Int?
    let createdAt: String
}

struct UpdateRoleRequest: Codable {
    let role: String
}

struct UpdateProfileRequest: Codable {
    let nickname: String?
    let avatarUrl: String?
}

// MARK: - Binding DTOs
struct CreateCoupleBindingResponse: Codable {
    let inviteCode: String
    let expiresIn: Int
}

struct AcceptCoupleBindingRequest: Codable {
    let inviteCode: String
}

struct CoupleBindingResponse: Codable {
    let id: Int64
    let partnerId: Int64
    let partnerNickname: String
    let partnerAvatarUrl: String?
    let boundAt: String
    let userAId: Int64?
    let userBId: Int64?
    let inviteCode: String?
    let status: String?
}

struct CreateFamilyGroupRequest: Codable {
    let name: String
}

struct JoinFamilyGroupRequest: Codable {
    let inviteCode: String
}

struct FamilyGroupResponse: Codable {
    let id: Int64
    let name: String
    let inviteCode: String
    let memberCount: Int
    let members: [FamilyMemberResponse]?
    let createdAt: String
    let creatorId: Int64?
    let maxMembers: Int?
}

struct FamilyMemberResponse: Codable {
    let userId: Int64
    let nickname: String
    let avatarUrl: String?
    let role: String
    let joinedAt: String
}

// MARK: - Session DTOs
struct CreateSessionRequest: Codable {
    let mode: String
}

struct SessionResponse: Codable {
    let id: Int64
    let roomCode: String
    let photographerId: Int64?
    let modelId: Int64?
    let photographerNickname: String?
    let modelNickname: String?
    let mode: String
    let status: String
    let photoCount: Int
    let totalExp: Int
    let startedAt: String?
    let endedAt: String?
    let createdAt: String
}

// MARK: - Photo DTOs
struct UploadPhotoRequest: Codable {
    let sessionId: Int64
    let poseScore: Double?
    let lightScore: Double?
    let compositionScore: Double?
    let faceScore: Double?
    let totalScore: Double?
    let expEarned: Int
}

struct RatePhotoRequest: Codable {
    let rating: Int
}

struct PhotoResponse: Codable {
    let id: Int64
    let sessionId: Int64
    let imageUrl: String
    let thumbnailUrl: String?
    let poseScore: Double?
    let lightScore: Double?
    let compositionScore: Double?
    let faceScore: Double?
    let totalScore: Double?
    let userRating: Int?
    let expEarned: Int
    let takenAt: String
}

// MARK: - Rank DTOs
struct AddExpRequest: Codable {
    let amount: Int
    let reason: String
}

struct ExpResponse: Codable {
    let currentExp: Int
    let addedExp: Int
    let tierLevel: Int
    let tierName: String
    let levelUp: Bool
    let previousTierLevel: Int?
    let expToNextLevel: Int
}

struct APILeaderboardResponse: Codable {
    let type: String
    let entries: [APILeaderboardEntry]
    let userRank: Int?
    let userEntry: APILeaderboardEntry?
}

struct APILeaderboardEntry: Codable {
    let rank: Int
    let userId: Int64
    let nickname: String
    let avatarUrl: String?
    let tierLevel: Int
    let tierName: String
    let experience: Int
    let photosTaken: Int
}

// MARK: - Pose DTOs
struct APIPoseResponse: Codable {
    let id: String
    let name: String
    let nameEn: String?
    let category: String
    let categoryDisplayName: String
    let categoryIcon: String
    let description: String?
    let descriptionEn: String?
    let imageUrl: String?
    let thumbnailUrl: String?
    let difficulty: Int
    let isPremium: Bool
    let viewCount: Int
    let useCount: Int
    let tips: [String]
    let isFavorite: Bool
    let createdAt: String
}

struct APIPoseListResponse: Codable {
    let poses: [APIPoseResponse]
    let total: Int
    let page: Int
    let pageSize: Int
}

struct APIPoseCategoryResponse: Codable {
    let code: String
    let displayName: String
    let icon: String
    let count: Int
}

// MARK: - Achievement DTOs
struct APIAchievementResponse: Codable {
    let id: String
    let code: String
    let name: String
    let nameEn: String?
    let description: String?
    let descriptionEn: String?
    let icon: String
    let category: String
    let categoryDisplayName: String
    let requirementValue: Int
    let expReward: Int
    let progress: Int
    let isUnlocked: Bool
    let unlockedAt: String?
    let progressPercent: Double
}

struct APIAchievementListResponse: Codable {
    let achievements: [APIAchievementResponse]
    let unlockedCount: Int
    let totalCount: Int
    let totalExpEarned: Int
}

struct APIAchievementUnlockResponse: Codable {
    let achievement: APIAchievementResponse
    let expEarned: Int
    let newTotalExp: Int
}

struct APIAchievementCategoryResponse: Codable {
    let code: String
    let displayName: String
    let unlockedCount: Int
    let totalCount: Int
}

// MARK: - Tier DTOs
struct TierResponse: Codable {
    let level: Int
    let name: String
    let minExp: Int
    let iconUrl: String?
    let color: String?
    let description: String?
}

// MARK: - Extension: Convert to Model
extension UserResponse {
    func toUser() -> User {
        User(
            id: uuid,
            username: nickname,
            displayName: nickname,
            email: email,
            avatarURL: avatarUrl,
            currentRole: UserRole(rawValue: currentRole.lowercased()) ?? .photographer,
            tier: UserTier(rawValue: tierLevel) ?? .t1,
            totalExp: experience,
            totalShotsAsPhotographer: photosTaken,
            totalShotsAsModel: 0,
            streakDays: 0,
            coupleBindingId: nil,
            createdAt: ISO8601DateFormatter().date(from: createdAt) ?? Date(),
            updatedAt: Date()
        )
    }
}

extension PhotoResponse {
    func toPhoto(photographerId: String, modelId: String?) -> Photo {
        Photo(
            id: String(id),
            sessionId: String(sessionId),
            photographerId: photographerId,
            modelId: modelId,
            imageURL: imageUrl,
            thumbnailURL: thumbnailUrl ?? imageUrl,
            poseScore: poseScore,
            lightScore: lightScore,
            compositionScore: compositionScore,
            faceScore: faceScore,
            totalScore: totalScore,
            modelRating: userRating,
            expEarned: expEarned,
            isPublic: false,
            createdAt: ISO8601DateFormatter().date(from: takenAt) ?? Date()
        )
    }
}

extension SessionResponse {
    func toPhotoSession() -> PhotoSession {
        PhotoSession(
            id: String(id),
            roomCode: roomCode,
            photographerId: photographerId != nil ? String(photographerId!) : "",
            modelId: modelId != nil ? String(modelId!) : nil,
            mode: mode == "SOLO" ? .solo : .remote,
            bindingType: nil,
            bindingId: nil,
            roleSwitches: 0,
            status: SessionStatus(rawValue: status.lowercased()) ?? .waiting,
            totalPhotos: photoCount,
            avgScore: nil,
            createdAt: ISO8601DateFormatter().date(from: createdAt) ?? Date(),
            endedAt: endedAt != nil ? ISO8601DateFormatter().date(from: endedAt!) : nil
        )
    }
}
