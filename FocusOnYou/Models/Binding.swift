//
//  Binding.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation

// MARK: - Binding Type
enum BindingType: String, Codable {
    case couple = "couple"
    case family = "family"

    var displayName: String {
        switch self {
        case .couple: return "情侣"
        case .family: return "亲友"
        }
    }

    var icon: String {
        switch self {
        case .couple: return "heart.fill"
        case .family: return "person.3.fill"
        }
    }
}

// MARK: - Binding Status
enum BindingStatus: String, Codable {
    case pending = "pending"
    case active = "active"
    case dissolved = "dissolved"
}

// MARK: - Couple Binding
struct CoupleBinding: Codable, Identifiable {
    let id: String
    let userAId: String
    let userBId: String
    let inviteCode: String
    var status: BindingStatus
    var anniversary: Date?
    var totalSessions: Int
    var totalPhotos: Int
    let createdAt: Date

    init(
        id: String = UUID().uuidString,
        userAId: String,
        userBId: String = "",
        inviteCode: String = CoupleBinding.generateInviteCode(),
        status: BindingStatus = .pending,
        anniversary: Date? = nil,
        totalSessions: Int = 0,
        totalPhotos: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.userAId = userAId
        self.userBId = userBId
        self.inviteCode = inviteCode
        self.status = status
        self.anniversary = anniversary
        self.totalSessions = totalSessions
        self.totalPhotos = totalPhotos
        self.createdAt = createdAt
    }

    static func generateInviteCode() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        return String((0..<8).map { _ in characters.randomElement()! })
    }
}

// MARK: - Family Group
struct FamilyGroup: Codable, Identifiable {
    let id: String
    var name: String
    let inviteCode: String
    let creatorId: String
    var maxMembers: Int
    var avatarURL: String?
    let createdAt: Date
    var members: [FamilyMember]

    init(
        id: String = UUID().uuidString,
        name: String,
        inviteCode: String = FamilyGroup.generateInviteCode(),
        creatorId: String,
        maxMembers: Int = 6,
        avatarURL: String? = nil,
        createdAt: Date = Date(),
        members: [FamilyMember] = []
    ) {
        self.id = id
        self.name = name
        self.inviteCode = inviteCode
        self.creatorId = creatorId
        self.maxMembers = maxMembers
        self.avatarURL = avatarURL
        self.createdAt = createdAt
        self.members = members
    }

    static func generateInviteCode() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        return String((0..<8).map { _ in characters.randomElement()! })
    }

    var memberCount: Int {
        members.count
    }

    var canAddMember: Bool {
        memberCount < maxMembers
    }
}

// MARK: - Family Member Role
enum FamilyMemberRole: String, Codable {
    case creator = "creator"
    case admin = "admin"
    case member = "member"

    var displayName: String {
        switch self {
        case .creator: return "创建者"
        case .admin: return "管理员"
        case .member: return "成员"
        }
    }
}

// MARK: - Family Member
struct FamilyMember: Codable, Identifiable {
    let id: String
    let groupId: String
    let userId: String
    var role: FamilyMemberRole
    let joinedAt: Date

    init(
        id: String = UUID().uuidString,
        groupId: String,
        userId: String,
        role: FamilyMemberRole = .member,
        joinedAt: Date = Date()
    ) {
        self.id = id
        self.groupId = groupId
        self.userId = userId
        self.role = role
        self.joinedAt = joinedAt
    }
}
