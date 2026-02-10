//
//  RankService.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation
import Combine

// MARK: - Rank Service
@MainActor
class RankService: ObservableObject {
    static let shared = RankService()

    @Published var globalEntries: [LeaderboardEntry] = []
    @Published var coupleEntries: [LeaderboardEntry] = []
    @Published var familyEntries: [LeaderboardEntry] = []
    @Published var myRank: Int?
    @Published var isLoading = false
    @Published var error: String?

    private let apiClient = APIClient.shared

    private init() {}

    // MARK: - Fetch Leaderboard
    func fetchLeaderboard(type: LeaderboardType) async {
        isLoading = true
        error = nil

        do {
            let response: APILeaderboardResponse = try await apiClient.request(
                endpoint: .leaderboard(type.rawValue),
                method: "GET"
            )

            let entries = response.entries.map { apiEntry in
                LeaderboardEntry(
                    rank: apiEntry.rank,
                    userId: String(apiEntry.userId),
                    name: apiEntry.nickname,
                    avatarURL: apiEntry.avatarUrl,
                    tier: UserTier(rawValue: apiEntry.tierLevel) ?? .t1,
                    exp: apiEntry.experience,
                    isCurrentUser: false
                )
            }

            switch type {
            case .global:
                globalEntries = entries
            case .couple:
                coupleEntries = entries
            case .family:
                familyEntries = entries
            }

            myRank = response.userRank

        } catch {
            self.error = error.localizedDescription
            // Fallback to mock data
            let mockEntries = LeaderboardEntry.mockEntries
            switch type {
            case .global:
                globalEntries = mockEntries
            case .couple:
                coupleEntries = mockEntries
            case .family:
                familyEntries = mockEntries
            }
        }

        isLoading = false
    }

    func getEntries(for type: LeaderboardType) -> [LeaderboardEntry] {
        switch type {
        case .global: return globalEntries
        case .couple: return coupleEntries
        case .family: return familyEntries
        }
    }

    // MARK: - Add Experience
    func addExperience(amount: Int, reason: String) async -> ExpResponse? {
        do {
            let request = AddExpRequest(amount: amount, reason: reason)
            let response: ExpResponse = try await apiClient.request(
                endpoint: .addExp,
                method: "POST",
                body: request
            )
            return response
        } catch {
            self.error = error.localizedDescription
            return nil
        }
    }
}
