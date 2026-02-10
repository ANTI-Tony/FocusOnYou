//
//  Pose.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation

// MARK: - Pose Category
enum PoseCategory: String, Codable, CaseIterable {
    case standing = "STANDING"
    case sitting = "SITTING"
    case squatting = "SQUATTING"
    case dynamic = "DYNAMIC"
    case couple = "COUPLE"
    case portrait = "PORTRAIT"
    case fullBody = "FULL_BODY"
    case creative = "CREATIVE"

    var displayName: String {
        switch self {
        case .standing: return "站姿"
        case .sitting: return "坐姿"
        case .squatting: return "蹲姿"
        case .dynamic: return "动态"
        case .couple: return "情侣"
        case .portrait: return "头像"
        case .fullBody: return "全身"
        case .creative: return "创意"
        }
    }

    var icon: String {
        switch self {
        case .standing: return "figure.stand"
        case .sitting: return "figure.seated.side.right"
        case .squatting: return "figure.flexibility"
        case .dynamic: return "figure.run"
        case .couple: return "heart.fill"
        case .portrait: return "person.crop.circle"
        case .fullBody: return "figure.arms.open"
        case .creative: return "sparkles"
        }
    }

    init(from string: String) {
        self = PoseCategory(rawValue: string.uppercased()) ?? .standing
    }
}

// MARK: - Pose Model
struct Pose: Codable, Identifiable {
    let id: String
    let name: String
    let nameEn: String?
    let category: PoseCategory
    let imageURL: String
    let thumbnailURL: String
    var skeletonData: [SkeletonPoint]?
    var difficulty: Int  // 1-5
    var isFavorite: Bool
    var isCustom: Bool
    var isPremium: Bool
    var tips: [String]
    let createdAt: Date
    var poseDescription: String?
    var descriptionEn: String?
    var viewCount: Int
    var useCount: Int

    var description: String? { poseDescription }

    init(
        id: String = UUID().uuidString,
        name: String,
        nameEn: String? = nil,
        category: PoseCategory,
        imageURL: String,
        thumbnailURL: String = "",
        skeletonData: [SkeletonPoint]? = nil,
        difficulty: Int = 1,
        isFavorite: Bool = false,
        isCustom: Bool = false,
        isPremium: Bool = false,
        tips: [String] = [],
        createdAt: Date = Date(),
        poseDescription: String? = nil,
        descriptionEn: String? = nil,
        viewCount: Int = 0,
        useCount: Int = 0
    ) {
        self.id = id
        self.name = name
        self.nameEn = nameEn
        self.category = category
        self.imageURL = imageURL
        self.thumbnailURL = thumbnailURL.isEmpty ? imageURL : thumbnailURL
        self.skeletonData = skeletonData
        self.difficulty = difficulty
        self.isFavorite = isFavorite
        self.isCustom = isCustom
        self.isPremium = isPremium
        self.tips = tips
        self.createdAt = createdAt
        self.poseDescription = poseDescription
        self.descriptionEn = descriptionEn
        self.viewCount = viewCount
        self.useCount = useCount
    }
}

// MARK: - Skeleton Point (for pose overlay)
struct SkeletonPoint: Codable {
    let name: String
    let x: Double
    let y: Double
    let confidence: Double

    init(name: String, x: Double, y: Double, confidence: Double = 1.0) {
        self.name = name
        self.x = x
        self.y = y
        self.confidence = confidence
    }
}

// MARK: - Mock Poses
extension Pose {
    static let mockPoses: [Pose] = [
        Pose(name: "自然站立", nameEn: "Natural Stand", category: .standing, imageURL: "pose_stand_1", difficulty: 1, tips: ["保持肩膀放松", "重心稍微偏向一侧", "下巴微微抬起"], poseDescription: "双脚与肩同宽自然站立，双手自然下垂或轻放身侧，目光平视前方，表情放松自然。"),
        Pose(name: "侧身回眸", nameEn: "Looking Back", category: .standing, imageURL: "pose_stand_2", difficulty: 2, tips: ["身体完全背对", "头转向肩膀方向", "眼神看向镜头"], poseDescription: "身体侧对镜头45度角，头部转向镜头方向，眼神带有故事感，肩膀微微后倾。"),
        Pose(name: "轻倚墙壁", nameEn: "Lean Against Wall", category: .standing, imageURL: "pose_stand_3", difficulty: 2, tips: ["背部轻轻靠墙", "一只脚踩在墙上", "双手可以插兜或交叉"], poseDescription: "单肩轻靠墙壁或柱子，重心放在靠近墙的腿上，另一条腿自然弯曲，姿态放松。"),
        Pose(name: "优雅落座", nameEn: "Natural Sit", category: .sitting, imageURL: "pose_sit_1", difficulty: 1, tips: ["背部挺直", "双手放在腿上", "微笑看向镜头"], poseDescription: "坐在椅子边缘三分之一处，背部挺直，双腿交叉或并拢侧放，双手自然放在膝盖上。"),
        Pose(name: "盘腿冥想", nameEn: "Floor Cross-legged", category: .sitting, imageURL: "pose_sit_2", difficulty: 2, tips: ["背部挺直", "手放在膝盖上", "表情放松自然"], poseDescription: "双腿盘坐，背部挺直，双手放在膝盖上或合十于胸前，闭眼或微微低垂。"),
        Pose(name: "低蹲特写", nameEn: "Natural Squat", category: .squatting, imageURL: "pose_squat_1", difficulty: 3, tips: ["膝盖不要超过脚尖太多", "手可以放在膝盖上", "保持平衡"], poseDescription: "完全蹲下，重心放低，可单手撑地或双手交叉放于膝盖，目光平视或微微上扬。"),
        Pose(name: "行走抓拍", nameEn: "Walking Capture", category: .dynamic, imageURL: "pose_dynamic_1", difficulty: 4, tips: ["步伐自然", "手臂摆动", "眼神可以看向前方"], poseDescription: "自然行走中抓拍，步伐要有节奏感，目光可看向前方或侧方，表情自然放松。"),
        Pose(name: "甜蜜对视", nameEn: "Looking at Each Other", category: .couple, imageURL: "pose_couple_1", difficulty: 2, tips: ["眼神要交流", "表情自然", "可以轻轻触碰对方"], poseDescription: "两人面对面站立，距离保持亲密但不过分，眼神交流，可轻握对方的手或搭肩。"),
        Pose(name: "背靠背", nameEn: "Back to Back", category: .couple, imageURL: "pose_couple_2", difficulty: 2, tips: ["背部贴紧", "可以交叉双臂", "头可以靠在一起"], poseDescription: "两人背对背站立，可微微侧头看向镜头或看向对方方向，体现默契与信任。"),
    ]
}

// MARK: - API Extension
extension APIPoseResponse {
    func toPose() -> Pose {
        Pose(
            id: id,
            name: name,
            nameEn: nameEn,
            category: PoseCategory(from: category),
            imageURL: imageUrl ?? "",
            thumbnailURL: thumbnailUrl ?? imageUrl ?? "",
            difficulty: difficulty,
            isFavorite: isFavorite,
            isPremium: isPremium,
            tips: tips,
            createdAt: ISO8601DateFormatter().date(from: createdAt) ?? Date(),
            poseDescription: description,
            descriptionEn: descriptionEn,
            viewCount: viewCount,
            useCount: useCount
        )
    }
}
