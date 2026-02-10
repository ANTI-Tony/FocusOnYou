//
//  Colors.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

// MARK: - App Color Theme (Dark Mode Primary)
extension Color {
    // MARK: - Background Colors
    static let appBackground = Color(hex: "0D0D0D")
    static let appBackgroundSecondary = Color(hex: "1A1A1A")
    static let appBackgroundTertiary = Color(hex: "252525")
    static let appCard = Color(hex: "1E1E1E")

    // MARK: - Primary Accent
    static let appAccent = Color(hex: "6C5CE7")
    static let appAccentLight = Color(hex: "A29BFE")
    static let appAccentDark = Color(hex: "5541D7")

    // MARK: - Secondary Accent
    static let appSecondary = Color(hex: "00CEC9")
    static let appSecondaryLight = Color(hex: "55EFC4")

    // MARK: - Text Colors
    static let appTextPrimary = Color(hex: "FFFFFF")
    static let appTextSecondary = Color(hex: "B0B0B0")
    static let appTextTertiary = Color(hex: "6B6B6B")
    static let appTextDisabled = Color(hex: "4A4A4A")

    // MARK: - Tier Colors
    static let tierT1 = Color(hex: "9E9E9E")  // 快门小白 - Gray
    static let tierT2 = Color(hex: "4CAF50")  // 构图学徒 - Green
    static let tierT3 = Color(hex: "2196F3")  // 光影猎手 - Blue
    static let tierT4 = Color(hex: "9C27B0")  // 姿势大师 - Purple
    static let tierT5 = Color(hex: "FF9800")  // 氛围感摄影师 - Orange
    static let tierT6 = Color(hex: "F44336")  // 专业指导师 - Red
    static let tierT7 = Color(hex: "FFD700")  // 宗师 - Gold

    // MARK: - Role Colors
    static let photographerRole = Color(hex: "6C5CE7")
    static let modelRole = Color(hex: "FD79A8")

    // MARK: - Status Colors
    static let appSuccess = Color(hex: "00B894")
    static let appWarning = Color(hex: "FDCB6E")
    static let appError = Color(hex: "E17055")

    // MARK: - Gradient
    static let gradientStart = Color(hex: "6C5CE7")
    static let gradientEnd = Color(hex: "A29BFE")

    // MARK: - Hex Initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Gradient Definitions
extension LinearGradient {
    static let appPrimaryGradient = LinearGradient(
        colors: [.gradientStart, .gradientEnd],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let photographerGradient = LinearGradient(
        colors: [Color(hex: "6C5CE7"), Color(hex: "A29BFE")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let modelGradient = LinearGradient(
        colors: [Color(hex: "FD79A8"), Color(hex: "FDCB6E")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
