//
//  ContentView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()
    @StateObject private var authViewModel = AuthViewModel()

    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()

            if !authViewModel.isAuthenticated {
                // Login View
                LoginView { user in
                    appState.currentUser = user
                    appState.isLoggedIn = true
                    appState.currentRole = user.currentRole
                    // Auto-select role for demo/WeChat users
                    appState.hasSelectedRole = true
                }
            } else if !appState.hasSelectedRole {
                // Role Selection
                RoleSelectionView()
            } else {
                // Main Tab View
                MainTabView()
            }
        }
        .preferredColorScheme(.dark)
        .environmentObject(appState)
        .environmentObject(authViewModel)
        .onAppear {
            // Sync auth state with app state
            if let user = authViewModel.currentUser {
                appState.currentUser = user
                appState.isLoggedIn = true
                appState.currentRole = user.currentRole
                appState.hasSelectedRole = true
            }
        }
        .onChange(of: authViewModel.currentUser) { _, user in
            if let user = user {
                appState.currentUser = user
                appState.isLoggedIn = true
                appState.currentRole = user.currentRole
                appState.hasSelectedRole = true
            } else {
                appState.currentUser = nil
                appState.isLoggedIn = false
                appState.hasSelectedRole = false
            }
        }
    }
}

#Preview {
    ContentView()
}
