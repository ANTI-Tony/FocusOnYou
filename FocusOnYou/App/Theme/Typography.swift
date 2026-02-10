//
//  Typography.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

// MARK: - App Typography
extension Font {
    // MARK: - Headings
    static let appLargeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
    static let appTitle = Font.system(size: 28, weight: .bold, design: .rounded)
    static let appTitle2 = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let appTitle3 = Font.system(size: 20, weight: .semibold, design: .rounded)

    // MARK: - Body Text
    static let appHeadline = Font.system(size: 17, weight: .semibold, design: .default)
    static let appBody = Font.system(size: 17, weight: .regular, design: .default)
    static let appCallout = Font.system(size: 16, weight: .regular, design: .default)
    static let appSubheadline = Font.system(size: 15, weight: .regular, design: .default)

    // MARK: - Small Text
    static let appFootnote = Font.system(size: 13, weight: .regular, design: .default)
    static let appCaption = Font.system(size: 12, weight: .regular, design: .default)
    static let appCaption2 = Font.system(size: 11, weight: .regular, design: .default)

    // MARK: - Special
    static let appTierName = Font.system(size: 14, weight: .bold, design: .rounded)
    static let appExpValue = Font.system(size: 24, weight: .bold, design: .monospaced)
    static let appButtonLabel = Font.system(size: 17, weight: .semibold, design: .rounded)
}

// MARK: - Text Style Modifiers
struct AppTextStyle: ViewModifier {
    let color: Color
    let font: Font

    func body(content: Content) -> some View {
        content
            .font(font)
            .foregroundColor(color)
    }
}

extension View {
    func appTextStyle(_ font: Font, color: Color = .appTextPrimary) -> some View {
        modifier(AppTextStyle(color: color, font: font))
    }
}
