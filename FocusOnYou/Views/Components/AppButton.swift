//
//  AppButton.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

// MARK: - Button Style
enum AppButtonStyle {
    case primary
    case secondary
    case outline
    case ghost
    case photographer
    case model
}

// MARK: - App Button
struct AppButton: View {
    let title: String
    let icon: String?
    let style: AppButtonStyle
    let isLoading: Bool
    let action: () -> Void

    init(
        _ title: String,
        icon: String? = nil,
        style: AppButtonStyle = .primary,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: textColor))
                        .scaleEffect(0.8)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    Text(title)
                        .font(.appButtonLabel)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .foregroundColor(textColor)
            .background(background)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: style == .outline ? 2 : 0)
            )
        }
        .disabled(isLoading)
    }

    private var background: some View {
        Group {
            switch style {
            case .primary:
                LinearGradient.appPrimaryGradient
            case .secondary:
                Color.appSecondary
            case .outline, .ghost:
                Color.clear
            case .photographer:
                LinearGradient.photographerGradient
            case .model:
                LinearGradient.modelGradient
            }
        }
    }

    private var textColor: Color {
        switch style {
        case .primary, .secondary, .photographer, .model:
            return .white
        case .outline:
            return .appAccent
        case .ghost:
            return .appTextSecondary
        }
    }

    private var borderColor: Color {
        switch style {
        case .outline:
            return .appAccent
        default:
            return .clear
        }
    }
}

// MARK: - Icon Button
struct IconButton: View {
    let icon: String
    let size: CGFloat
    let color: Color
    let backgroundColor: Color
    let action: () -> Void

    init(
        icon: String,
        size: CGFloat = 44,
        color: Color = .appTextPrimary,
        backgroundColor: Color = .appBackgroundSecondary,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.size = size
        self.color = color
        self.backgroundColor = backgroundColor
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundColor(color)
                .frame(width: size, height: size)
                .background(backgroundColor)
                .clipShape(Circle())
        }
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 16) {
        AppButton("开始拍摄", icon: "camera.fill", style: .primary) {}
        AppButton("拍照者", icon: "camera.fill", style: .photographer) {}
        AppButton("被拍者", icon: "person.fill", style: .model) {}
        AppButton("设置", style: .outline) {}
        AppButton("取消", style: .ghost) {}

        HStack(spacing: 16) {
            IconButton(icon: "xmark") {}
            IconButton(icon: "camera.fill", color: .appAccent) {}
            IconButton(icon: "arrow.triangle.2.circlepath") {}
        }
    }
    .padding()
    .background(Color.appBackground)
}
