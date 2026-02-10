//
//  SettingsView.swift
//  FocusOnYou
//
//  Settings and preferences page
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showLogoutAlert = false
    @State private var showClearCacheAlert = false

    // Settings
    @AppStorage("enableSound") private var enableSound = true
    @AppStorage("enableVibration") private var enableVibration = true
    @AppStorage("autoSavePhotos") private var autoSavePhotos = true
    @AppStorage("highQualityPhotos") private var highQualityPhotos = true
    @AppStorage("showScoreAfterCapture") private var showScoreAfterCapture = true

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Camera Settings
                        SettingsSection(title: "相机设置") {
                            SettingsToggle(
                                icon: "photo.badge.checkmark",
                                title: "自动保存照片",
                                subtitle: "拍摄后自动保存到相册",
                                isOn: $autoSavePhotos
                            )

                            SettingsToggle(
                                icon: "sparkles.rectangle.stack",
                                title: "高画质模式",
                                subtitle: "使用最高分辨率拍摄",
                                isOn: $highQualityPhotos
                            )

                            SettingsToggle(
                                icon: "star.circle",
                                title: "拍摄后显示评分",
                                subtitle: "每次拍摄后展示AI评分",
                                isOn: $showScoreAfterCapture
                            )
                        }

                        // Notification Settings
                        SettingsSection(title: "通知与反馈") {
                            SettingsToggle(
                                icon: "speaker.wave.2",
                                title: "音效",
                                subtitle: "快门声和提示音",
                                isOn: $enableSound
                            )

                            SettingsToggle(
                                icon: "iphone.radiowaves.left.and.right",
                                title: "震动反馈",
                                subtitle: "操作时震动提示",
                                isOn: $enableVibration
                            )
                        }

                        // Account Settings
                        SettingsSection(title: "账号") {
                            NavigationLink {
                                EditProfileView()
                            } label: {
                                SettingsRowContent(
                                    icon: "person.circle",
                                    title: "个人资料",
                                    subtitle: appState.currentUser?.displayName ?? "未设置"
                                )
                            }

                            NavigationLink {
                                AccountSecurityView()
                            } label: {
                                SettingsRowContent(
                                    icon: "key",
                                    title: "账号安全",
                                    subtitle: "密码与登录方式"
                                )
                            }

                            NavigationLink {
                                NotificationSettingsView()
                            } label: {
                                SettingsRowContent(
                                    icon: "bell",
                                    title: "推送通知",
                                    subtitle: "管理通知偏好"
                                )
                            }
                        }

                        // Storage
                        SettingsSection(title: "存储") {
                            SettingsButton(
                                icon: "trash",
                                title: "清除缓存",
                                subtitle: "释放存储空间",
                                color: .appWarning
                            ) {
                                showClearCacheAlert = true
                            }
                        }

                        // About
                        SettingsSection(title: "关于") {
                            NavigationLink {
                                TermsOfServiceView()
                            } label: {
                                SettingsRowContent(
                                    icon: "doc.text",
                                    title: "用户协议",
                                    subtitle: nil
                                )
                            }

                            NavigationLink {
                                PrivacyPolicyView()
                            } label: {
                                SettingsRowContent(
                                    icon: "hand.raised",
                                    title: "隐私政策",
                                    subtitle: nil
                                )
                            }

                            SettingsLink(
                                icon: "star",
                                title: "给我们评分",
                                subtitle: nil
                            ) {
                                // Open App Store
                                if let url = URL(string: "https://apps.apple.com/app/id123456789") {
                                    UIApplication.shared.open(url)
                                }
                            }

                            SettingsInfo(
                                icon: "info.circle",
                                title: "版本",
                                value: Bundle.main.appVersion
                            )
                        }

                        // Logout Button
                        Button(action: { showLogoutAlert = true }) {
                            HStack {
                                Spacer()
                                Text("退出登录")
                                    .font(.appHeadline)
                                    .foregroundColor(.appError)
                                Spacer()
                            }
                            .padding(.vertical, 16)
                            .background(Color.appCard)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                        Spacer(minLength: 40)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.appTextPrimary)
                    }
                }
            }
            .alert("退出登录", isPresented: $showLogoutAlert) {
                Button("取消", role: .cancel) {}
                Button("退出", role: .destructive) {
                    Task {
                        await authViewModel.logout()
                        dismiss()
                    }
                }
            } message: {
                Text("确定要退出当前账号吗？")
            }
            .alert("清除缓存", isPresented: $showClearCacheAlert) {
                Button("取消", role: .cancel) {}
                Button("清除", role: .destructive) {
                    // Clear cache
                }
            } message: {
                Text("这将清除所有缓存数据，照片不会被删除")
            }
        }
    }
}

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

            VStack(spacing: 0) {
                content
            }
            .background(Color.appCard)
            .cornerRadius(12)
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Settings Toggle
struct SettingsToggle: View {
    let icon: String
    let title: String
    let subtitle: String?
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.appAccent)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.appSubheadline)
                        .foregroundColor(.appTextPrimary)

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.appCaption)
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
        }
        .tint(.appAccent)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Settings Link
struct SettingsLink: View {
    let icon: String
    let title: String
    let subtitle: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.appAccent)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.appSubheadline)
                        .foregroundColor(.appTextPrimary)

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.appCaption)
                            .foregroundColor(.appTextSecondary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.appTextTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }
}

// MARK: - Settings Button
struct SettingsButton: View {
    let icon: String
    let title: String
    let subtitle: String?
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.appSubheadline)
                        .foregroundColor(.appTextPrimary)

                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.appCaption)
                            .foregroundColor(.appTextSecondary)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }
}

// MARK: - Settings Info
struct SettingsInfo: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.appAccent)
                .frame(width: 28)

            Text(title)
                .font(.appSubheadline)
                .foregroundColor(.appTextPrimary)

            Spacer()

            Text(value)
                .font(.appSubheadline)
                .foregroundColor(.appTextSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Settings Row Content (for NavigationLink)
struct SettingsRowContent: View {
    let icon: String
    let title: String
    let subtitle: String?

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.appAccent)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.appSubheadline)
                    .foregroundColor(.appTextPrimary)

                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.appCaption)
                        .foregroundColor(.appTextSecondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.appTextTertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Bundle Extension
extension Bundle {
    var appVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
        .environmentObject(AuthViewModel())
}
