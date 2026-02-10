//
//  LoginView.swift
//  FocusOnYou
//
//  Login screen with Apple Sign In and WeChat
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showDemoLogin = false
    @State private var demoNickname = ""

    var onLoginSuccess: (User) -> Void

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.appBackground, Color.appBackgroundSecondary],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Logo and Welcome
                VStack(spacing: 24) {
                    // App Icon
                    ZStack {
                        Circle()
                            .fill(LinearGradient.appPrimaryGradient)
                            .frame(width: 120, height: 120)

                        Image(systemName: "camera.fill")
                            .font(.system(size: 48, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .shadow(color: .appAccent.opacity(0.3), radius: 20, x: 0, y: 10)

                    // Title
                    VStack(spacing: 8) {
                        Text("FocusOnYou")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.appTextPrimary)

                        Text("让每一张照片都完美")
                            .font(.appSubheadline)
                            .foregroundColor(.appTextSecondary)
                    }
                }
                .padding(.bottom, 60)

                // Features
                VStack(spacing: 16) {
                    LoginFeatureRow(icon: "video.fill", text: "实时远程指导拍摄")
                    LoginFeatureRow(icon: "wand.and.stars", text: "AI 智能评分分析")
                    LoginFeatureRow(icon: "trophy.fill", text: "段位系统成长激励")
                    LoginFeatureRow(icon: "heart.fill", text: "情侣专属互动模式")
                }
                .padding(.horizontal, 40)

                Spacer()

                // Login Buttons
                VStack(spacing: 12) {
                    // WeChat Login (Primary)
                    Button(action: loginWithWeChat) {
                        HStack(spacing: 12) {
                            Image(systemName: "message.fill")
                                .font(.system(size: 20))
                            Text("微信登录")
                                .font(.appHeadline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color(red: 0.07, green: 0.73, blue: 0.31)) // WeChat green
                        .cornerRadius(27)
                    }

                    // Apple Sign In
                    SignInWithAppleButton(
                        onRequest: { request in
                            request.requestedScopes = [.fullName, .email]
                        },
                        onCompletion: { result in
                            Task {
                                await authViewModel.handleAppleSignIn(result: result)
                            }
                        }
                    )
                    .signInWithAppleButtonStyle(.white)
                    .frame(height: 54)
                    .cornerRadius(27)

                    // Demo Login (for development)
                    Button(action: { showDemoLogin = true }) {
                        HStack {
                            Image(systemName: "person.fill")
                            Text("体验模式")
                        }
                        .font(.appHeadline)
                        .foregroundColor(.appTextSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.appCard)
                        .cornerRadius(27)
                    }

                    // Terms
                    Text("登录即表示同意《用户协议》和《隐私政策》")
                        .font(.appCaption2)
                        .foregroundColor(.appTextTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }

            // Loading overlay
            if authViewModel.isLoading {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()

                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
            }
        }
        .sheet(isPresented: $showDemoLogin) {
            DemoLoginSheet(nickname: $demoNickname) {
                Task {
                    await authViewModel.loginAsDemo(nickname: demoNickname.isEmpty ? "体验用户" : demoNickname)
                }
            }
            .presentationDetents([.height(280)])
            .presentationDragIndicator(.visible)
        }
        .alert("登录失败", isPresented: $authViewModel.showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(authViewModel.errorMessage ?? "请稍后重试")
        }
        .onChange(of: authViewModel.currentUser) { _, user in
            if let user = user {
                onLoginSuccess(user)
            }
        }
    }

    // MARK: - WeChat Login
    private func loginWithWeChat() {
        // WeChat SDK not integrated - use demo login for now
        // In production, this would call WXApi.sendReq()
        Task {
            await authViewModel.loginAsDemo(nickname: "微信用户")
        }
    }
}

// MARK: - Login Feature Row
struct LoginFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.appAccent)
                .frame(width: 32)

            Text(text)
                .font(.appSubheadline)
                .foregroundColor(.appTextSecondary)

            Spacer()
        }
    }
}

// MARK: - Demo Login Sheet
struct DemoLoginSheet: View {
    @Binding var nickname: String
    @Environment(\.dismiss) var dismiss
    let onLogin: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("体验模式")
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)
                .padding(.top, 8)

            VStack(alignment: .leading, spacing: 8) {
                Text("昵称")
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)

                TextField("输入你的昵称", text: $nickname)
                    .font(.appBody)
                    .foregroundColor(.appTextPrimary)
                    .padding()
                    .background(Color.appCard)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)

            AppButton("开始体验", icon: "arrow.right", style: .primary) {
                onLogin()
                dismiss()
            }
            .padding(.horizontal, 20)

            Text("体验模式数据仅保存在本地")
                .font(.appCaption2)
                .foregroundColor(.appTextTertiary)

            Spacer()
        }
        .padding(.top, 20)
        .background(Color.appBackground)
    }
}

#Preview {
    LoginView { user in
        print("Logged in: \(user.displayName)")
    }
    .environmentObject(AuthViewModel())
}
