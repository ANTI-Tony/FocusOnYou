//
//  PhotoSession.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation

// MARK: - Session Mode
enum SessionMode: String, Codable {
    case remote = "remote"
    case solo = "solo"
    case challenge = "challenge"

    var displayName: String {
        switch self {
        case .remote: return "远程拍摄"
        case .solo: return "单人模式"
        case .challenge: return "段位挑战"
        }
    }

    var icon: String {
        switch self {
        case .remote: return "wifi"
        case .solo: return "person.fill"
        case .challenge: return "trophy.fill"
        }
    }
}

// MARK: - Session Status
enum SessionStatus: String, Codable {
    case waiting = "waiting"
    case active = "active"
    case ended = "ended"
}

// MARK: - Photo Session
struct PhotoSession: Codable, Identifiable {
    let id: String
    let roomCode: String
    var photographerId: String
    var modelId: String?
    var mode: SessionMode
    var bindingType: BindingType?
    var bindingId: String?
    var roleSwitches: Int
    var status: SessionStatus
    var totalPhotos: Int
    var avgScore: Double?
    let createdAt: Date
    var endedAt: Date?

    init(
        id: String = UUID().uuidString,
        roomCode: String = PhotoSession.generateRoomCode(),
        photographerId: String,
        modelId: String? = nil,
        mode: SessionMode = .remote,
        bindingType: BindingType? = nil,
        bindingId: String? = nil,
        roleSwitches: Int = 0,
        status: SessionStatus = .waiting,
        totalPhotos: Int = 0,
        avgScore: Double? = nil,
        createdAt: Date = Date(),
        endedAt: Date? = nil
    ) {
        self.id = id
        self.roomCode = roomCode
        self.photographerId = photographerId
        self.modelId = modelId
        self.mode = mode
        self.bindingType = bindingType
        self.bindingId = bindingId
        self.roleSwitches = roleSwitches
        self.status = status
        self.totalPhotos = totalPhotos
        self.avgScore = avgScore
        self.createdAt = createdAt
        self.endedAt = endedAt
    }

    static func generateRoomCode() -> String {
        let characters = "0123456789"
        return String((0..<6).map { _ in characters.randomElement()! })
    }

    var duration: TimeInterval? {
        guard let ended = endedAt else { return nil }
        return ended.timeIntervalSince(createdAt)
    }

    var formattedDuration: String? {
        guard let duration = duration else { return nil }
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Photo
struct Photo: Codable, Identifiable {
    let id: String
    let sessionId: String
    let photographerId: String
    var modelId: String?
    let imageURL: String
    let thumbnailURL: String
    var poseScore: Double?
    var lightScore: Double?
    var compositionScore: Double?
    var faceScore: Double?
    var totalScore: Double?
    var modelRating: Int?  // 1-5
    var expEarned: Int
    var isPublic: Bool
    let createdAt: Date

    init(
        id: String = UUID().uuidString,
        sessionId: String,
        photographerId: String,
        modelId: String? = nil,
        imageURL: String,
        thumbnailURL: String,
        poseScore: Double? = nil,
        lightScore: Double? = nil,
        compositionScore: Double? = nil,
        faceScore: Double? = nil,
        totalScore: Double? = nil,
        modelRating: Int? = nil,
        expEarned: Int = 0,
        isPublic: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.sessionId = sessionId
        self.photographerId = photographerId
        self.modelId = modelId
        self.imageURL = imageURL
        self.thumbnailURL = thumbnailURL
        self.poseScore = poseScore
        self.lightScore = lightScore
        self.compositionScore = compositionScore
        self.faceScore = faceScore
        self.totalScore = totalScore
        self.modelRating = modelRating
        self.expEarned = expEarned
        self.isPublic = isPublic
        self.createdAt = createdAt
    }

    var scoreBreakdown: [(String, Double, String)] {
        var breakdown: [(String, Double, String)] = []
        if let score = poseScore {
            breakdown.append(("姿势", score, "figure.stand"))
        }
        if let score = lightScore {
            breakdown.append(("光线", score, "sun.max.fill"))
        }
        if let score = compositionScore {
            breakdown.append(("构图", score, "square.grid.3x3"))
        }
        if let score = faceScore {
            breakdown.append(("人脸", score, "face.smiling"))
        }
        return breakdown
    }
}
