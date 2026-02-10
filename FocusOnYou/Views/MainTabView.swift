//
//  MainTabView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab Content
            Group {
                switch selectedTab {
                case 0:
                    HomeView()
                case 1:
                    PoseLibraryView()
                case 3:
                    LeaderboardView()
                case 4:
                    ProfileView()
                default:
                    HomeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab) {
                // Open camera
                appState.startSession(mode: .solo)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .fullScreenCover(isPresented: $appState.isInSession) {
            CameraView()
        }
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let onCameraPress: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            // Home
            TabBarButton(icon: "house.fill", title: "首页", isSelected: selectedTab == 0) {
                selectedTab = 0
            }

            // Pose Library
            TabBarButton(icon: "figure.stand", title: "姿势", isSelected: selectedTab == 1) {
                selectedTab = 1
            }

            // Camera Button (Center)
            Button(action: onCameraPress) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.appPrimaryGradient)
                        .frame(width: 56, height: 56)
                        .shadow(color: .appAccent.opacity(0.4), radius: 10, x: 0, y: 4)

                    Image(systemName: "camera.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .offset(y: -20)

            // Leaderboard
            TabBarButton(icon: "trophy.fill", title: "排行", isSelected: selectedTab == 3) {
                selectedTab = 3
            }

            // Profile
            TabBarButton(icon: "person.fill", title: "我的", isSelected: selectedTab == 4) {
                selectedTab = 4
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 28)
        .background(
            Color.appBackgroundSecondary
                .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: -5)
        )
    }
}

// MARK: - Tab Bar Button
struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .appAccent : .appTextTertiary)

                Text(title)
                    .font(.appCaption2)
                    .foregroundColor(isSelected ? .appAccent : .appTextTertiary)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Tab Views (using detailed views)
struct PoseLibraryView: View {
    var body: some View {
        PoseLibraryDetailView()
    }
}

struct LeaderboardView: View {
    var body: some View {
        LeaderboardDetailView()
    }
}

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var showSettings = false
    @State private var showAchievements = false
    @State private var showBindingView = false
    @State private var showGallery = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(LinearGradient.appPrimaryGradient)
                        .frame(width: 100, height: 100)

                    Text(String(appState.currentUser?.displayName.prefix(1) ?? "?"))
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.top, 20)

                // Name and Role
                VStack(spacing: 8) {
                    Text(appState.currentUser?.displayName ?? "用户")
                        .font(.appTitle2)
                        .foregroundColor(.appTextPrimary)

                    HStack(spacing: 8) {
                        Image(systemName: appState.currentRole.icon)
                        Text(appState.currentRole.displayName)
                    }
                    .font(.appCaption)
                    .foregroundColor(appState.currentRole == .photographer ? .photographerRole : .modelRole)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.appCard)
                    .cornerRadius(12)
                }

                // Tier (Photographer only)
                if appState.currentRole == .photographer, let user = appState.currentUser {
                    TierProgressView(tier: user.tier, currentExp: user.totalExp)
                        .padding(.horizontal, 20)
                }

                // Stats
                if let user = appState.currentUser {
                    HStack(spacing: 0) {
                        StatItem(value: "\(user.totalShotsAsPhotographer)", label: "拍摄次数")
                        StatItem(value: "\(user.streakDays)", label: "连续天数")
                        StatItem(value: "\(user.tier.rawValue)", label: "当前段位")
                    }
                    .background(Color.appCard)
                    .cornerRadius(16)
                    .padding(.horizontal, 20)
                }

                // Menu Items
                VStack(spacing: 2) {
                    ProfileMenuItem(icon: "heart.fill", title: "情侣绑定", color: .modelRole) {
                        showBindingView = true
                    }
                    ProfileMenuItem(icon: "person.3.fill", title: "亲友圈", color: .appSecondary) {
                        showBindingView = true
                    }
                    ProfileMenuItem(icon: "photo.on.rectangle", title: "我的相册", color: .appAccent) {
                        showGallery = true
                    }
                    ProfileMenuItem(icon: "trophy.fill", title: "成就徽章", color: .tierT7) {
                        showAchievements = true
                    }
                    ProfileMenuItem(icon: "gearshape.fill", title: "设置", color: .appTextSecondary) {
                        showSettings = true
                    }
                }
                .background(Color.appCard)
                .cornerRadius(16)
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 120) // Space for tab bar
        }
        .background(Color.appBackground)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showAchievements) {
            AchievementView()
        }
        .sheet(isPresented: $showBindingView) {
            NavigationStack {
                BindingView()
            }
        }
        .sheet(isPresented: $showGallery) {
            NavigationStack {
                PhotoGalleryView(sessionId: nil)
            }
        }
    }
}

struct StatItem: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)

            Text(label)
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 32)

                Text(title)
                    .font(.appSubheadline)
                    .foregroundColor(.appTextPrimary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.appTextTertiary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AppState())
}
