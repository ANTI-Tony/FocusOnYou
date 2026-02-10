//
//  AccountSecurityView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct AccountSecurityView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @State private var showChangePassword = false
    @State private var showDeleteAccount = false

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Login Methods
                        SecuritySection(title: "登录方式") {
                            SecurityRow(
                                icon: "applelogo",
                                title: "Apple 登录",
                                status: appState.currentUser?.email == nil ? "已绑定" : "未绑定",
                                isLinked: appState.currentUser?.email == nil
                            )

                            Divider().background(Color.appBackgroundSecondary)

                            SecurityRow(
                                icon: "envelope.fill",
                                title: "邮箱登录",
                                status: appState.currentUser?.email ?? "未绑定",
                                isLinked: appState.currentUser?.email != nil
                            )
                        }

                        // Password
                        SecuritySection(title: "密码") {
                            Button(action: { showChangePassword = true }) {
                                HStack(spacing: 14) {
                                    Image(systemName: "key.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.appAccent)
                                        .frame(width: 28)

                                    Text("修改密码")
                                        .font(.appSubheadline)
                                        .foregroundColor(.appTextPrimary)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14))
                                        .foregroundColor(.appTextTertiary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                        }

                        // Account Management
                        SecuritySection(title: "账号管理") {
                            Button(action: { showDeleteAccount = true }) {
                                HStack(spacing: 14) {
                                    Image(systemName: "trash.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.appError)
                                        .frame(width: 28)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("注销账号")
                                            .font(.appSubheadline)
                                            .foregroundColor(.appError)

                                        Text("永久删除账号及所有数据")
                                            .font(.appCaption)
                                            .foregroundColor(.appTextSecondary)
                                    }

                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("账号安全")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.appTextPrimary)
                    }
                }
            }
            .sheet(isPresented: $showChangePassword) {
                ChangePasswordView()
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
            .alert("注销账号", isPresented: $showDeleteAccount) {
                Button("取消", role: .cancel) {}
                Button("注销", role: .destructive) {
                    // Delete account
                }
        } message: {
            Text("注销后，您的账号和所有数据将被永久删除，且无法恢复。确定要继续吗？")
        }
    }
}

// MARK: - Security Section
struct SecuritySection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                content
            }
            .background(Color.appCard)
            .cornerRadius(12)
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Security Row
struct SecurityRow: View {
    let icon: String
    let title: String
    let status: String
    let isLinked: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(isLinked ? .appAccent : .appTextTertiary)
                .frame(width: 28)

            Text(title)
                .font(.appSubheadline)
                .foregroundColor(.appTextPrimary)

            Spacer()

            HStack(spacing: 8) {
                Text(status)
                    .font(.appCaption)
                    .foregroundColor(isLinked ? .green : .appTextSecondary)

                if isLinked {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.system(size: 16))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Change Password View
struct ChangePasswordView: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

    var isValid: Bool {
        !currentPassword.isEmpty &&
        newPassword.count >= 8 &&
        newPassword == confirmPassword
    }

    var body: some View {
        VStack(spacing: 24) {
            Text("修改密码")
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)

            VStack(spacing: 16) {
                SecureInputField(
                    title: "当前密码",
                    placeholder: "输入当前密码",
                    text: $currentPassword
                )

                SecureInputField(
                    title: "新密码",
                    placeholder: "至少8位字符",
                    text: $newPassword
                )

                SecureInputField(
                    title: "确认新密码",
                    placeholder: "再次输入新密码",
                    text: $confirmPassword
                )

                if !confirmPassword.isEmpty && newPassword != confirmPassword {
                    Text("两次输入的密码不一致")
                        .font(.appCaption)
                        .foregroundColor(.appError)
                }
            }
            .padding(.horizontal, 20)

            AppButton(isLoading ? "保存中..." : "保存", style: .primary) {
                changePassword()
            }
            .disabled(!isValid || isLoading)
            .padding(.horizontal, 20)

            Spacer()
        }
        .padding(.top, 24)
        .background(Color.appBackground)
        .alert("错误", isPresented: $showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private func changePassword() {
        isLoading = true
        // TODO: Call API to change password
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isLoading = false
            dismiss()
        }
    }
}

// MARK: - Secure Input Field
struct SecureInputField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    @State private var isSecure = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)

            HStack {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }

                Button(action: { isSecure.toggle() }) {
                    Image(systemName: isSecure ? "eye.slash" : "eye")
                        .foregroundColor(.appTextTertiary)
                }
            }
            .font(.appBody)
            .foregroundColor(.appTextPrimary)
            .padding()
            .background(Color.appCard)
            .cornerRadius(12)
        }
    }
}

#Preview {
    AccountSecurityView()
        .environmentObject(AppState())
}
