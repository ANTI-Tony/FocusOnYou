//
//  RoleCard.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct RoleCard: View {
    let role: UserRole
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 20) {
                // Icon
                ZStack {
                    Circle()
                        .fill(isSelected ? roleGradient : LinearGradient(colors: [Color.appBackgroundTertiary], startPoint: .top, endPoint: .bottom))
                        .frame(width: 80, height: 80)

                    Image(systemName: role.icon)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(isSelected ? .white : .appTextSecondary)
                }

                // Text
                VStack(spacing: 8) {
                    Text(role.displayName)
                        .font(.appTitle3)
                        .foregroundColor(.appTextPrimary)

                    Text(role.englishName)
                        .font(.appCaption)
                        .foregroundColor(.appTextTertiary)
                }

                // Description
                Text(role.description)
                    .font(.appFootnote)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 8)
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.appCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(isSelected ? roleColor : Color.clear, lineWidth: 2)
                    )
            )
            .shadow(color: isSelected ? roleColor.opacity(0.3) : .clear, radius: 20, x: 0, y: 10)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }

    private var roleColor: Color {
        role == .photographer ? .photographerRole : .modelRole
    }

    private var roleGradient: LinearGradient {
        role == .photographer ? .photographerGradient : .modelGradient
    }
}

#Preview {
    VStack(spacing: 20) {
        RoleCard(role: .photographer, isSelected: true) {}
        RoleCard(role: .model, isSelected: false) {}
    }
    .padding()
    .background(Color.appBackground)
}
