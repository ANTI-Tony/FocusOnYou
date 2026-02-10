//
//  AuthViewModel.swift
//  FocusOnYou
//
//  Authentication ViewModel with Apple Sign In support
//

import Foundation
import Combine
import AuthenticationServices

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var errorMessage: String?
    @Published var showError = false

    private let apiClient = APIClient.shared

    // MARK: - Token Management
    var accessToken: String? {
        UserDefaults.standard.string(forKey: "access_token")
    }

    var isLoggedIn: Bool {
        accessToken != nil
    }

    init() {
        checkAuthState()
    }

    func checkAuthState() {
        if let token = accessToken {
            isAuthenticated = true
            Task {
                await fetchCurrentUser()
            }
        }
    }

    // MARK: - Apple Sign In
    func handleAppleSignIn(result: Result<ASAuthorization, Error>) async {
        isLoading = true
        errorMessage = nil

        switch result {
        case .success(let authorization):
            if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
                await processAppleCredential(appleIDCredential)
            }
        case .failure(let error):
            errorMessage = "Apple 登录失败: \(error.localizedDescription)"
            showError = true
        }

        isLoading = false
    }

    private func processAppleCredential(_ credential: ASAuthorizationAppleIDCredential) async {
        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8),
              let authCode = credential.authorizationCode,
              let authCodeString = String(data: authCode, encoding: .utf8) else {
            errorMessage = "无法获取 Apple 凭证"
            showError = true
            return
        }

        var fullName: String?
        if let nameComponents = credential.fullName {
            let givenName = nameComponents.givenName ?? ""
            let familyName = nameComponents.familyName ?? ""
            fullName = "\(givenName) \(familyName)".trimmingCharacters(in: .whitespaces)
            if fullName?.isEmpty == true {
                fullName = nil
            }
        }

        let email = credential.email

        do {
            let request = AppleLoginRequest(
                idToken: tokenString,
                authorizationCode: authCodeString,
                fullName: fullName,
                email: email
            )

            let response: AuthResponse = try await apiClient.request(
                endpoint: .appleLogin,
                method: "POST",
                body: request
            )

            await apiClient.saveTokens(access: response.accessToken, refresh: response.refreshToken)

            currentUser = response.user.toUser()
            isAuthenticated = true

        } catch {
            errorMessage = "登录失败: \(error.localizedDescription)"
            showError = true
        }
    }

    // MARK: - Demo Login (for development)
    func loginAsDemo(nickname: String) async {
        isLoading = true

        // Create demo user locally without backend
        let user = User(
            id: UUID().uuidString,
            username: "demo_\(UUID().uuidString.prefix(8))",
            displayName: nickname,
            email: nil,
            avatarURL: nil,
            currentRole: .photographer,
            tier: .t1,
            totalExp: 0,
            totalShotsAsPhotographer: 0,
            totalShotsAsModel: 0,
            streakDays: 0,
            coupleBindingId: nil,
            createdAt: Date(),
            updatedAt: Date()
        )

        currentUser = user
        isAuthenticated = true

        // Save locally
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: "demo_user")
            UserDefaults.standard.set("demo_token", forKey: "access_token")
        }

        isLoading = false
    }

    // MARK: - Fetch Current User
    func fetchCurrentUser() async {
        guard isLoggedIn else { return }

        do {
            let response: UserResponse = try await apiClient.request(
                endpoint: .currentUser,
                method: "GET"
            )
            currentUser = response.toUser()
        } catch {
            // Try to load from local storage
            if let data = UserDefaults.standard.data(forKey: "demo_user"),
               let user = try? JSONDecoder().decode(User.self, from: data) {
                currentUser = user
            }
        }
    }

    // MARK: - Update Role
    func updateRole(_ role: UserRole) async {
        guard var user = currentUser else { return }

        user.currentRole = role
        currentUser = user

        // Save locally
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: "demo_user")
        }

        // Try to update on server (if connected)
        do {
            let request = UpdateRoleRequest(role: role.rawValue.uppercased())
            let _: UserResponse = try await apiClient.request(
                endpoint: .updateRole,
                method: "PUT",
                body: request
            )
        } catch {
            // Ignore server error, we've updated locally
        }
    }

    // MARK: - Add Experience
    func addExperience(_ amount: Int, reason: String) async {
        guard var user = currentUser, user.currentRole == .photographer else { return }

        user.totalExp += amount
        user.tier = UserTier.tier(for: user.totalExp)
        currentUser = user

        // Save locally
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: "demo_user")
        }

        // Try to update on server
        do {
            let request = AddExpRequest(amount: amount, reason: reason)
            let _: ExpResponse = try await apiClient.request(
                endpoint: .addExp,
                method: "POST",
                body: request
            )
        } catch {
            // Ignore server error
        }
    }

    // MARK: - Logout
    func logout() async {
        await apiClient.clearTokens()
        UserDefaults.standard.removeObject(forKey: "demo_user")
        currentUser = nil
        isAuthenticated = false
    }
}
