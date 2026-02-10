//
//  HomeView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @State private var showRoleSheet = false
    @State private var showJoinSheet = false
    @State private var showScanner = false
    @State private var roomCode = ""

    var body: some View {
        NavigationStack(path: $appState.navigationPath) {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header
                        headerSection

                        // Quick Actions
                        quickActionsSection

                        // Stats (Photographer only)
                        if appState.currentRole == .photographer {
                            statsSection
                        }

                        // Recent Sessions
                        recentSessionsSection

                        // Features
                        featuresSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showRoleSheet) {
                RoleSwitchSheet()
                    .presentationDetents([.height(400)])
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showJoinSheet) {
                JoinSessionSheet(roomCode: $roomCode)
                    .presentationDetents([.height(300)])
                    .presentationDragIndicator(.visible)
            }
            .fullScreenCover(isPresented: $showScanner) {
                QRScannerView()
                    .environmentObject(appState)
            }
        }
    }

    // MARK: - Header Section
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.appSubheadline)
                    .foregroundColor(.appTextSecondary)

                Text(appState.currentUser?.displayName ?? "拍照达人")
                    .font(.appTitle)
                    .foregroundColor(.appTextPrimary)
            }

            Spacer()

            // Role Switch Button
            Button(action: { showRoleSheet = true }) {
                HStack(spacing: 6) {
                    Image(systemName: appState.currentRole.icon)
                        .font(.system(size: 14, weight: .semibold))
                    Text(appState.currentRole.displayName)
                        .font(.appCaption)
                        .fontWeight(.medium)
                }
                .foregroundColor(roleColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(roleColor.opacity(0.15))
                .cornerRadius(20)
            }
        }
        .padding(.top, 20)
    }

    // MARK: - Quick Actions
    private var quickActionsSection: some View {
        VStack(spacing: 16) {
            // Main Action Button
            Button(action: startSession) {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 56, height: 56)

                        Image(systemName: appState.currentRole == .photographer ? "camera.fill" : "video.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(appState.currentRole == .photographer ? "开始拍摄" : "加入拍摄")
                            .font(.appTitle3)
                            .foregroundColor(.white)

                        Text(appState.currentRole == .photographer ? "创建房间邀请他人" : "输入房间码加入")
                            .font(.appCaption)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Spacer()

                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(20)
                .background(roleGradient)
                .cornerRadius(24)
            }

            // Secondary Actions
            HStack(spacing: 12) {
                SecondaryActionButton(
                    icon: "person.2.fill",
                    title: "一键约拍",
                    subtitle: "绑定好友"
                ) {
                    // Quick invite
                }

                SecondaryActionButton(
                    icon: "qrcode.viewfinder",
                    title: "扫码加入",
                    subtitle: "扫描二维码"
                ) {
                    showScanner = true
                }

                if appState.currentRole == .photographer {
                    SecondaryActionButton(
                        icon: "person.fill",
                        title: "单人模式",
                        subtitle: "自拍练习"
                    ) {
                        // Solo mode
                    }
                }
            }
        }
    }

    // MARK: - Stats Section
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("我的段位")
                .font(.appHeadline)
                .foregroundColor(.appTextPrimary)

            if let user = appState.currentUser {
                TierProgressView(tier: user.tier, currentExp: user.totalExp)
            }
        }
    }

    // MARK: - Recent Sessions
    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("最近拍摄")
                    .font(.appHeadline)
                    .foregroundColor(.appTextPrimary)

                Spacer()

                NavigationLink(destination: SessionHistoryView()) {
                    Text("查看全部")
                        .font(.appCaption)
                        .foregroundColor(.appAccent)
                }
            }

            // Empty State (replace with real data when available)
            VStack(spacing: 16) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 48))
                    .foregroundColor(.appTextTertiary)

                Text("还没有拍摄记录")
                    .font(.appSubheadline)
                    .foregroundColor(.appTextSecondary)

                Text("开始你的第一次拍摄吧")
                    .font(.appCaption)
                    .foregroundColor(.appTextTertiary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
            .background(Color.appCard)
            .cornerRadius(16)
        }
    }

    // MARK: - Features Section
    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("功能")
                .font(.appHeadline)
                .foregroundColor(.appTextPrimary)

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 12) {
                NavigationLink(destination: PoseLibraryDetailView()) {
                    FeatureCardContent(
                        icon: "figure.stand",
                        title: "姿势参考",
                        color: .appAccent
                    )
                }

                NavigationLink(destination: LeaderboardDetailView()) {
                    FeatureCardContent(
                        icon: "trophy.fill",
                        title: "排行榜",
                        color: .tierT7
                    )
                }

                NavigationLink(destination: BindingView()) {
                    FeatureCardContent(
                        icon: "heart.fill",
                        title: "情侣绑定",
                        color: .modelRole
                    )
                }

                NavigationLink(destination: PhotoGalleryView(sessionId: nil)) {
                    FeatureCardContent(
                        icon: "photo.on.rectangle",
                        title: "我的相册",
                        color: .appSecondary
                    )
                }
            }
        }
    }

    // MARK: - Helpers
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "早上好"
        case 12..<14: return "中午好"
        case 14..<18: return "下午好"
        default: return "晚上好"
        }
    }

    private var roleColor: Color {
        appState.currentRole == .photographer ? .photographerRole : .modelRole
    }

    private var roleGradient: LinearGradient {
        appState.currentRole == .photographer ? .photographerGradient : .modelGradient
    }

    private func startSession() {
        if appState.currentRole == .photographer {
            // Create session
            let session = appState.startSession(mode: .remote)
            print("Created room: \(session.roomCode)")
        } else {
            // Join session
            showJoinSheet = true
        }
    }
}

// MARK: - Feature Card Content (for NavigationLink)
struct FeatureCardContent: View {
    let icon: String
    let title: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.15))
                .cornerRadius(12)

            Text(title)
                .font(.appSubheadline)
                .fontWeight(.medium)
                .foregroundColor(.appTextPrimary)

            Spacer()
        }
        .padding(16)
        .background(Color.appCard)
        .cornerRadius(16)
    }
}

// MARK: - Secondary Action Button
struct SecondaryActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(.appAccent)

                VStack(spacing: 2) {
                    Text(title)
                        .font(.appCaption)
                        .fontWeight(.medium)
                        .foregroundColor(.appTextPrimary)

                    Text(subtitle)
                        .font(.appCaption2)
                        .foregroundColor(.appTextTertiary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.appCard)
            .cornerRadius(16)
        }
    }
}

// MARK: - Feature Card
struct FeatureCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                    .frame(width: 40, height: 40)
                    .background(color.opacity(0.15))
                    .cornerRadius(12)

                Text(title)
                    .font(.appSubheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.appTextPrimary)

                Spacer()
            }
            .padding(16)
            .background(Color.appCard)
            .cornerRadius(16)
        }
    }
}

// MARK: - Role Switch Sheet
struct RoleSwitchSheet: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("切换角色")
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)
                .padding(.top, 8)

            VStack(spacing: 12) {
                RoleOptionRow(
                    role: .photographer,
                    isSelected: appState.currentRole == .photographer
                ) {
                    appState.selectRole(.photographer)
                    dismiss()
                }

                RoleOptionRow(
                    role: .model,
                    isSelected: appState.currentRole == .model
                ) {
                    appState.selectRole(.model)
                    dismiss()
                }
            }
            .padding(.horizontal, 20)

            Text("段位系统仅对拍照者生效")
                .font(.appCaption)
                .foregroundColor(.appTextTertiary)

            Spacer()
        }
        .padding(.top, 20)
        .background(Color.appBackground)
    }
}

struct RoleOptionRow: View {
    let role: UserRole
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: role.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(isSelected ? .white : roleColor)
                    .frame(width: 44, height: 44)
                    .background(isSelected ? roleColor : roleColor.opacity(0.15))
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 2) {
                    Text(role.displayName)
                        .font(.appHeadline)
                        .foregroundColor(.appTextPrimary)

                    Text(role.englishName)
                        .font(.appCaption)
                        .foregroundColor(.appTextSecondary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(roleColor)
                        .font(.system(size: 24))
                }
            }
            .padding(16)
            .background(Color.appCard)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? roleColor : .clear, lineWidth: 2)
            )
        }
    }

    private var roleColor: Color {
        role == .photographer ? .photographerRole : .modelRole
    }
}

// MARK: - Join Session Sheet
struct JoinSessionSheet: View {
    @Binding var roomCode: String
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("加入拍摄")
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)
                .padding(.top, 8)

            VStack(alignment: .leading, spacing: 8) {
                Text("房间码")
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)

                TextField("输入6位房间码", text: $roomCode)
                    .font(.appTitle)
                    .foregroundColor(.appTextPrimary)
                    .multilineTextAlignment(.center)
                    .keyboardType(.numberPad)
                    .padding()
                    .background(Color.appCard)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)

            AppButton("加入", icon: "arrow.right", style: .primary) {
                // Join session
                dismiss()
            }
            .padding(.horizontal, 20)
            .disabled(roomCode.count != 6)

            Spacer()
        }
        .padding(.top, 20)
        .background(Color.appBackground)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState())
}
