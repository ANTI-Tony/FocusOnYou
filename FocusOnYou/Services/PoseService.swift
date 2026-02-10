//
//  PoseService.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation
import Combine

// MARK: - Pose Service
@MainActor
class PoseService: ObservableObject {
    static let shared = PoseService()

    @Published var poses: [Pose] = []
    @Published var categories: [PoseCategoryInfo] = []
    @Published var favorites: [Pose] = []
    @Published var isLoading = false
    @Published var error: String?

    private let apiClient = APIClient.shared

    private init() {}

    // MARK: - Fetch All Poses
    func fetchPoses(page: Int = 0, size: Int = 20) async {
        isLoading = true
        error = nil

        do {
            let response: APIPoseListResponse = try await apiClient.request(
                endpoint: .poses,
                method: "GET"
            )
            poses = response.poses.map { $0.toPose() }
        } catch {
            self.error = error.localizedDescription
            // Fallback to mock data
            poses = Pose.mockPoses
        }

        isLoading = false
    }

    // MARK: - Fetch Poses by Category
    func fetchPoses(category: PoseCategory) async -> [Pose] {
        do {
            let response: APIPoseListResponse = try await apiClient.request(
                endpoint: .posesByCategory(category.rawValue),
                method: "GET"
            )
            return response.poses.map { $0.toPose() }
        } catch {
            // Fallback to mock data filtered by category
            return Pose.mockPoses.filter { $0.category == category }
        }
    }

    // MARK: - Fetch Categories
    func fetchCategories() async {
        do {
            let response: [APIPoseCategoryResponse] = try await apiClient.request(
                endpoint: .poseCategories,
                method: "GET"
            )
            categories = response.map { category in
                PoseCategoryInfo(
                    category: PoseCategory(from: category.code),
                    displayName: category.displayName,
                    icon: category.icon,
                    count: category.count
                )
            }
        } catch {
            // Generate from enum
            categories = PoseCategory.allCases.map { category in
                let count = Pose.mockPoses.filter { $0.category == category }.count
                return PoseCategoryInfo(
                    category: category,
                    displayName: category.displayName,
                    icon: category.icon,
                    count: count
                )
            }
        }
    }

    // MARK: - Fetch Popular Poses
    func fetchPopularPoses(limit: Int = 10) async -> [Pose] {
        do {
            let response: [APIPoseResponse] = try await apiClient.request(
                endpoint: .popularPoses,
                method: "GET"
            )
            return response.map { $0.toPose() }
        } catch {
            return Array(Pose.mockPoses.prefix(limit))
        }
    }

    // MARK: - Search Poses
    func searchPoses(query: String) async -> [Pose] {
        guard !query.isEmpty else { return [] }

        do {
            let response: [APIPoseResponse] = try await apiClient.request(
                endpoint: .searchPoses(query),
                method: "GET"
            )
            return response.map { $0.toPose() }
        } catch {
            // Local search fallback
            return Pose.mockPoses.filter { pose in
                pose.name.localizedCaseInsensitiveContains(query) ||
                (pose.nameEn?.localizedCaseInsensitiveContains(query) ?? false) ||
                (pose.poseDescription?.localizedCaseInsensitiveContains(query) ?? false)
            }
        }
    }

    // MARK: - Get Pose Detail
    func getPoseDetail(id: String) async -> Pose? {
        do {
            let response: APIPoseResponse = try await apiClient.request(
                endpoint: .poseDetail(id),
                method: "GET"
            )
            return response.toPose()
        } catch {
            return poses.first { $0.id == id } ?? Pose.mockPoses.first { $0.id == id }
        }
    }

    // MARK: - Use Pose
    func usePose(_ pose: Pose) async {
        do {
            let _: APIPoseResponse = try await apiClient.request(
                endpoint: .usePose(pose.id),
                method: "POST"
            )
        } catch {
            // Silent fail for tracking
        }
    }

    // MARK: - Favorites
    func fetchFavorites() async {
        do {
            let response: [APIPoseResponse] = try await apiClient.request(
                endpoint: .favoritePoses,
                method: "GET"
            )
            favorites = response.map { $0.toPose() }
        } catch {
            favorites = Pose.mockPoses.filter { $0.isFavorite }
        }
    }

    func addToFavorites(_ pose: Pose) async -> Bool {
        do {
            let _: APIPoseResponse = try await apiClient.request(
                endpoint: .addFavoritePose(pose.id),
                method: "POST"
            )
            if !favorites.contains(where: { $0.id == pose.id }) {
                var updatedPose = pose
                updatedPose.isFavorite = true
                favorites.append(updatedPose)
            }
            return true
        } catch {
            return false
        }
    }

    func removeFromFavorites(_ pose: Pose) async -> Bool {
        do {
            let _: EmptyResponse = try await apiClient.request(
                endpoint: .removeFavoritePose(pose.id),
                method: "DELETE"
            )
            favorites.removeAll { $0.id == pose.id }
            return true
        } catch {
            return false
        }
    }

    func toggleFavorite(_ pose: Pose) async -> Bool {
        if favorites.contains(where: { $0.id == pose.id }) {
            return await removeFromFavorites(pose)
        } else {
            return await addToFavorites(pose)
        }
    }
}

// MARK: - Supporting Types
struct PoseCategoryInfo: Identifiable {
    let id = UUID()
    let category: PoseCategory
    let displayName: String
    let icon: String
    let count: Int
}

struct EmptyResponse: Codable {}
