//
//  NotificationSettingsView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI
import UserNotifications

struct NotificationSettingsView: View {
    @Environment(\.dismiss) var dismiss
    @State private var notificationsEnabled = false
    @State private var isLoading = true

    // Notification Types
    @AppStorage("notifyInvites") private var notifyInvites = true
    @AppStorage("notifyAchievements") private var notifyAchievements = true
    @AppStorage("notifyReminders") private var notifyReminders = true
    @AppStorage("notifyUpdates") private var notifyUpdates = false

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            if isLoading {
                ProgressView()
                    .tint(.appAccent)
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        // System Permission Status
                        systemPermissionSection

                        if notificationsEnabled {
                            // Notification Categories
                            notificationCategoriesSection

                            // Quiet Hours
                            quietHoursSection
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(.top, 16)
                }
            }
        }
        .navigationTitle("推送通知")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            checkNotificationStatus()
        }
    }

    // MARK: - System Permission Section
    private var systemPermissionSection: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Image(systemName: notificationsEnabled ? "bell.badge.fill" : "bell.slash.fill")
                    .font(.system(size: 24))
                    .foregroundColor(notificationsEnabled ? .appAccent : .appTextTertiary)
                    .frame(width: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text("通知权限")
                        .font(.appSubheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.appTextPrimary)

                    Text(notificationsEnabled ? "已开启" : "未开启")
                        .font(.appCaption)
                        .foregroundColor(notificationsEnabled ? .green : .appTextSecondary)
                }

                Spacer()

                if !notificationsEnabled {
                    Button("去开启") {
                        openSettings()
                    }
                    .font(.appSubheadline)
                    .foregroundColor(.appAccent)
                }
            }
            .padding(16)
        }
        .background(Color.appCard)
        .cornerRadius(12)
        .padding(.horizontal, 20)
    }

    // MARK: - Notification Categories
    private var notificationCategoriesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("通知类型")
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                NotificationToggle(
                    icon: "person.2.fill",
                    title: "约拍邀请",
                    subtitle: "收到好友邀请时通知",
                    isOn: $notifyInvites
                )

                Divider().background(Color.appBackgroundSecondary)

                NotificationToggle(
                    icon: "trophy.fill",
                    title: "成就解锁",
                    subtitle: "解锁新成就时通知",
                    isOn: $notifyAchievements
                )

                Divider().background(Color.appBackgroundSecondary)

                NotificationToggle(
                    icon: "calendar.badge.clock",
                    title: "拍摄提醒",
                    subtitle: "约定拍摄时间提醒",
                    isOn: $notifyReminders
                )

                Divider().background(Color.appBackgroundSecondary)

                NotificationToggle(
                    icon: "arrow.down.circle.fill",
                    title: "版本更新",
                    subtitle: "有新版本时通知",
                    isOn: $notifyUpdates
                )
            }
            .background(Color.appCard)
            .cornerRadius(12)
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Quiet Hours
    private var quietHoursSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("免打扰")
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    Image(systemName: "moon.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.purple)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("勿扰模式")
                            .font(.appSubheadline)
                            .foregroundColor(.appTextPrimary)

                        Text("跟随系统勿扰设置")
                            .font(.appCaption)
                            .foregroundColor(.appTextSecondary)
                    }

                    Spacer()

                    Text("系统")
                        .font(.appCaption)
                        .foregroundColor(.appTextTertiary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .background(Color.appCard)
            .cornerRadius(12)
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Helpers
    private func checkNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                notificationsEnabled = settings.authorizationStatus == .authorized
                isLoading = false
            }
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Notification Toggle
struct NotificationToggle: View {
    let icon: String
    let title: String
    let subtitle: String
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

                    Text(subtitle)
                        .font(.appCaption)
                        .foregroundColor(.appTextSecondary)
                }
            }
        }
        .tint(.appAccent)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    NotificationSettingsView()
}
