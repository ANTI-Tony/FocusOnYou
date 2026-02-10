//
//  EditProfileView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = UserProfileViewModel()

    @State private var displayName: String = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var avatarImage: Image?
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showSuccess = false

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Avatar Section
                        avatarSection

                        // Name Section
                        nameSection

                        // User Info (Read Only)
                        userInfoSection

                        // Save Button
                        AppButton("保存修改", style: .primary) {
                            saveProfile()
                        }
                        .disabled(displayName.isEmpty || isLoading)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    }
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                }

                if isLoading {
                    Color.black.opacity(0.3).ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.5)
                }
            }
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                        .foregroundColor(.appTextSecondary)
                }
            }
            .onAppear {
                displayName = appState.currentUser?.displayName ?? ""
            }
            .alert("错误", isPresented: $showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        .alert("保存成功", isPresented: $showSuccess) {
            Button("确定", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("个人资料已更新")
        }
    }

    // MARK: - Avatar Section
    private var avatarSection: some View {
        VStack(spacing: 16) {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                ZStack {
                    if let avatarImage = avatarImage {
                        avatarImage
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                    } else if let avatarURL = appState.currentUser?.avatarURL,
                              let url = URL(string: avatarURL) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            defaultAvatar
                        }
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                    } else {
                        defaultAvatar
                    }

                    // Edit Badge
                    Circle()
                        .fill(Color.appAccent)
                        .frame(width: 32, height: 32)
                        .overlay(
                            Image(systemName: "camera.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                        )
                        .offset(x: 35, y: 35)
                }
            }
            .onChange(of: selectedPhoto) { _, newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        avatarImage = Image(uiImage: uiImage)
                    }
                }
            }

            Text("点击更换头像")
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
        }
    }

    private var defaultAvatar: some View {
        Circle()
            .fill(Color.appAccent.opacity(0.2))
            .frame(width: 100, height: 100)
            .overlay(
                Text(String((appState.currentUser?.displayName ?? "U").prefix(1)))
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.appAccent)
            )
    }

    // MARK: - Name Section
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("昵称")
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)

            TextField("输入昵称", text: $displayName)
                .font(.appBody)
                .foregroundColor(.appTextPrimary)
                .padding()
                .background(Color.appCard)
                .cornerRadius(12)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - User Info Section
    private var userInfoSection: some View {
        VStack(spacing: 0) {
            if let user = appState.currentUser {
                InfoRow(title: "用户ID", value: String(user.id.prefix(8)) + "...")

                Divider()
                    .background(Color.appBackgroundSecondary)

                if let email = user.email {
                    InfoRow(title: "邮箱", value: email)

                    Divider()
                        .background(Color.appBackgroundSecondary)
                }

                InfoRow(title: "注册时间", value: formatDate(user.createdAt))

                Divider()
                    .background(Color.appBackgroundSecondary)

                InfoRow(title: "当前段位", value: user.tier.displayName)
            }
        }
        .background(Color.appCard)
        .cornerRadius(12)
        .padding(.horizontal, 20)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        return formatter.string(from: date)
    }

    private func saveProfile() {
        isLoading = true

        Task {
            let success = await viewModel.updateProfile(
                displayName: displayName,
                avatarUrl: nil // TODO: Upload avatar and get URL
            )

            isLoading = false

            if success {
                // Update app state
                if var user = appState.currentUser {
                    user.displayName = displayName
                    appState.currentUser = user
                }
                showSuccess = true
            } else {
                errorMessage = viewModel.error ?? "保存失败，请重试"
                showError = true
            }
        }
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.appSubheadline)
                .foregroundColor(.appTextSecondary)

            Spacer()

            Text(value)
                .font(.appSubheadline)
                .foregroundColor(.appTextPrimary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AppState())
}
