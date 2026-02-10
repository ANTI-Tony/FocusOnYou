//
//  PoseLibraryDetailView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct PoseLibraryDetailView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedCategory: PoseCategory? = nil
    @State private var searchText = ""
    @State private var showFavoritesOnly = false
    @State private var poses = Pose.mockPoses
    @State private var selectedPose: Pose?
    @State private var showPoseDetail = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                header

                // Category Filter
                categoryFilter

                // Poses Grid
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(filteredPoses) { pose in
                            PoseGridItem(pose: pose, onFavorite: {
                                toggleFavorite(pose)
                            }, onTap: {
                                selectedPose = pose
                                showPoseDetail = true
                            })
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
        }
        .sheet(isPresented: $showPoseDetail) {
            if let pose = selectedPose {
                PoseDetailView(pose: pose)
            }
        }
    }

    // MARK: - Header
    private var header: some View {
        VStack(spacing: 16) {
            HStack {
                Text("姿势参考")
                    .font(.appLargeTitle)
                    .foregroundColor(.appTextPrimary)

                Spacer()

                Button(action: { showFavoritesOnly.toggle() }) {
                    Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                        .font(.system(size: 20))
                        .foregroundColor(showFavoritesOnly ? .modelRole : .appTextSecondary)
                }

                Button(action: {}) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.appAccent)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            // Search Bar
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.appTextTertiary)

                TextField("搜索姿势...", text: $searchText)
                    .font(.appBody)
                    .foregroundColor(.appTextPrimary)

                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.appTextTertiary)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.appCard)
            .cornerRadius(12)
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Category Filter
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                CategoryChip(
                    title: "全部",
                    icon: "square.grid.2x2",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }

                ForEach(PoseCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        title: category.displayName,
                        icon: category.icon,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }

    // MARK: - Filtered Poses
    private var filteredPoses: [Pose] {
        var result = poses

        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }

        if showFavoritesOnly {
            result = result.filter { $0.isFavorite }
        }

        if !searchText.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }

        return result
    }

    private func toggleFavorite(_ pose: Pose) {
        if let index = poses.firstIndex(where: { $0.id == pose.id }) {
            poses[index].isFavorite.toggle()
        }
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(.appCaption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : .appTextSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.appAccent : Color.appCard)
            .cornerRadius(20)
        }
    }
}

// MARK: - Pose Grid Item
struct PoseGridItem: View {
    let pose: Pose
    let onFavorite: () -> Void
    let onTap: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topTrailing) {
                // Placeholder for pose image
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [Color.appBackgroundTertiary, Color.appCard],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(3/4, contentMode: .fit)
                    .overlay(
                        VStack(spacing: 8) {
                            Image(systemName: pose.category.icon)
                                .font(.system(size: 32))
                                .foregroundColor(.appTextTertiary)

                            Text(pose.name)
                                .font(.appCaption)
                                .foregroundColor(.appTextSecondary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .padding(8)
                    )

                // Favorite Button
                Button(action: onFavorite) {
                    Image(systemName: pose.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 14))
                        .foregroundColor(pose.isFavorite ? .modelRole : .white)
                        .padding(8)
                        .background(Color.black.opacity(0.4))
                        .clipShape(Circle())
                }
                .padding(6)

                // Difficulty Badge
                VStack {
                    Spacer()
                    HStack {
                        ForEach(0..<pose.difficulty, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.system(size: 8))
                                .foregroundColor(.tierT7)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(10)
                    .padding(6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    }
}

#Preview {
    PoseLibraryDetailView()
        .environmentObject(AppState())
}
