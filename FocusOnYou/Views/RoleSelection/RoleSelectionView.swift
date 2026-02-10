//
//  RoleSelectionView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct RoleSelectionView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedRole: UserRole = .photographer
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            // Background
            Color.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 12) {
                    Text("选择你的角色")
                        .font(.appLargeTitle)
                        .foregroundColor(.appTextPrimary)

                    Text("你可以随时切换角色")
                        .font(.appSubheadline)
                        .foregroundColor(.appTextSecondary)
                }
                .padding(.top, 60)
                .padding(.bottom, 40)

                // Role Cards
                VStack(spacing: 16) {
                    RoleCard(
                        role: .photographer,
                        isSelected: selectedRole == .photographer
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedRole = .photographer
                        }
                    }

                    RoleCard(
                        role: .model,
                        isSelected: selectedRole == .model
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedRole = .model
                        }
                    }
                }
                .padding(.horizontal, 24)

                Spacer()

                // Tier Info (only for photographer)
                if selectedRole == .photographer {
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.appAccent)
                        Text("拍照者可获得段位和经验值")
                            .font(.appFootnote)
                            .foregroundColor(.appTextSecondary)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .background(Color.appBackgroundSecondary)
                    .cornerRadius(20)
                    .transition(.opacity.combined(with: .scale))
                }

                Spacer()

                // Continue Button
                VStack(spacing: 16) {
                    AppButton(
                        "继续",
                        icon: "arrow.right",
                        style: selectedRole == .photographer ? .photographer : .model
                    ) {
                        confirmSelection()
                    }

                    Text("段位系统仅对拍照者生效")
                        .font(.appCaption)
                        .foregroundColor(.appTextTertiary)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                isAnimating = true
            }
        }
    }

    private func confirmSelection() {
        appState.selectRole(selectedRole)
        if appState.currentUser == nil {
            // Create demo user for now
            appState.createDemoUser(displayName: "拍照达人")
        }
    }
}

#Preview {
    RoleSelectionView()
        .environmentObject(AppState())
}
