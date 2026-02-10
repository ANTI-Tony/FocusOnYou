//
//  AppState.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI
import Combine

// MARK: - Navigation Destination
enum NavigationDestination: Hashable {
    case roleSelection
    case home
    case camera
    case poseLibrary
    case profile
    case settings
    case binding
    case leaderboard
    case session(String)  // room code
}

// MARK: - App State
@MainActor
class AppState: ObservableObject {
    // MARK: - User State
    @Published var currentUser: User?
    @Published var isLoggedIn: Bool = false
    @Published var hasSelectedRole: Bool = false

    // MARK: - Role State
    @Published var currentRole: UserRole = .photographer {
        didSet {
            if var user = currentUser {
                user.currentRole = currentRole
                currentUser = user
                saveUserState()
            }
        }
    }

    // MARK: - Navigation
    @Published var navigationPath = NavigationPath()
    @Published var selectedTab: Int = 0

    // MARK: - Session State
    @Published var currentSession: PhotoSession?
    @Published var isInSession: Bool = false
    @Published var selectedPose: Pose?

    // MARK: - Binding State
    @Published var coupleBinding: CoupleBinding?
    @Published var familyGroups: [FamilyGroup] = []

    // MARK: - UI State
    @Published var showRoleSheet: Bool = false
    @Published var showBindingSheet: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Keys
    private let userDefaultsKey = "focusonyou_user"
    private let roleSelectedKey = "focusonyou_role_selected"

    // MARK: - Initialization
    init() {
        loadUserState()
    }

    // MARK: - User Management
    func loadUserState() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            self.currentUser = user
            self.currentRole = user.currentRole
            self.isLoggedIn = true
        }
        self.hasSelectedRole = UserDefaults.standard.bool(forKey: roleSelectedKey)
    }

    func saveUserState() {
        guard let user = currentUser else { return }
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        }
    }

    func createDemoUser(displayName: String) {
        let user = User(
            username: "user_\(UUID().uuidString.prefix(8))",
            displayName: displayName,
            currentRole: currentRole
        )
        currentUser = user
        isLoggedIn = true
        saveUserState()
    }

    func logout() {
        currentUser = nil
        isLoggedIn = false
        hasSelectedRole = false
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        UserDefaults.standard.set(false, forKey: roleSelectedKey)
        navigationPath = NavigationPath()
    }

    // MARK: - Role Management
    func selectRole(_ role: UserRole) {
        currentRole = role
        hasSelectedRole = true
        UserDefaults.standard.set(true, forKey: roleSelectedKey)
    }

    func switchRole() {
        currentRole = currentRole == .photographer ? .model : .photographer
    }

    // MARK: - Experience Management
    func addExperience(_ amount: Int) {
        guard var user = currentUser, currentRole == .photographer else { return }
        user.totalExp += amount
        user.tier = UserTier.tier(for: user.totalExp)
        currentUser = user
        saveUserState()
    }

    // MARK: - Session Management
    func startSession(mode: SessionMode) -> PhotoSession {
        guard let user = currentUser else {
            fatalError("Cannot start session without user")
        }
        let session = PhotoSession(
            photographerId: user.id,
            mode: mode
        )
        currentSession = session
        isInSession = true
        return session
    }

    func endSession() {
        if var user = currentUser, let session = currentSession, currentRole == .photographer {
            user.totalShotsAsPhotographer += session.totalPhotos
            currentUser = user
            saveUserState()
        }
        currentSession = nil
        isInSession = false
    }

    // MARK: - Navigation
    func navigateTo(_ destination: NavigationDestination) {
        navigationPath.append(destination)
    }

    func popNavigation() {
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
    }

    func popToRoot() {
        navigationPath = NavigationPath()
    }
}
