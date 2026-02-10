//
//  UserProfileViewModel.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation
import Combine

@MainActor
class UserProfileViewModel: ObservableObject {
    @Published var user: User?
    @Published var coupleBinding: CoupleBinding?
    @Published var familyGroups: [FamilyGroup] = []
    @Published var isLoading = false
    @Published var error: String?

    private let apiClient = APIClient.shared

    // MARK: - Fetch Current User
    func fetchCurrentUser() async {
        isLoading = true
        error = nil

        do {
            let response: UserResponse = try await apiClient.request(
                endpoint: .currentUser,
                method: "GET"
            )
            user = response.toUser()
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Update Profile
    func updateProfile(displayName: String?, avatarUrl: String?) async -> Bool {
        isLoading = true
        error = nil

        do {
            let request = UpdateProfileRequest(nickname: displayName, avatarUrl: avatarUrl)
            let response: UserResponse = try await apiClient.request(
                endpoint: .updateProfile,
                method: "PUT",
                body: request
            )
            user = response.toUser()
            isLoading = false
            return true
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return false
        }
    }

    // MARK: - Update Role
    func updateRole(_ role: UserRole) async -> Bool {
        isLoading = true
        error = nil

        do {
            let request = UpdateRoleRequest(role: role.rawValue.uppercased())
            let response: UserResponse = try await apiClient.request(
                endpoint: .updateRole,
                method: "PUT",
                body: request
            )
            user = response.toUser()
            isLoading = false
            return true
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return false
        }
    }

    // MARK: - Couple Binding
    func createCoupleBinding() async -> String? {
        isLoading = true
        error = nil

        do {
            let response: CreateCoupleBindingResponse = try await apiClient.request(
                endpoint: .createCoupleBinding,
                method: "POST"
            )
            isLoading = false
            return response.inviteCode
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return nil
        }
    }

    func acceptCoupleBinding(code: String) async -> Bool {
        isLoading = true
        error = nil

        do {
            let request = AcceptCoupleBindingRequest(inviteCode: code)
            let response: CoupleBindingResponse = try await apiClient.request(
                endpoint: .acceptCoupleBinding,
                method: "POST",
                body: request
            )
            let currentUserId = user?.id ?? ""
            coupleBinding = CoupleBinding(
                id: String(response.id),
                userAId: currentUserId,
                userBId: String(response.partnerId),
                inviteCode: response.inviteCode ?? code,
                status: .active,
                createdAt: ISO8601DateFormatter().date(from: response.boundAt) ?? Date()
            )
            isLoading = false
            return true
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return false
        }
    }

    func fetchCoupleBinding() async {
        do {
            let response: CoupleBindingResponse = try await apiClient.request(
                endpoint: .getCoupleBinding,
                method: "GET"
            )
            let currentUserId = user?.id ?? ""
            coupleBinding = CoupleBinding(
                id: String(response.id),
                userAId: currentUserId,
                userBId: String(response.partnerId),
                inviteCode: response.inviteCode ?? "",
                status: BindingStatus(rawValue: response.status ?? "active") ?? .active,
                createdAt: ISO8601DateFormatter().date(from: response.boundAt) ?? Date()
            )
        } catch {
            coupleBinding = nil
        }
    }

    func dissolveCoupleBinding() async -> Bool {
        isLoading = true
        error = nil

        do {
            let _: EmptyResponse = try await apiClient.request(
                endpoint: .dissolveCoupleBinding,
                method: "DELETE"
            )
            coupleBinding = nil
            isLoading = false
            return true
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return false
        }
    }

    // MARK: - Family Group
    func createFamilyGroup(name: String) async -> FamilyGroup? {
        isLoading = true
        error = nil

        do {
            let request = CreateFamilyGroupRequest(name: name)
            let response: FamilyGroupResponse = try await apiClient.request(
                endpoint: .createFamilyGroup,
                method: "POST",
                body: request
            )
            let currentUserId = user?.id ?? ""
            let group = FamilyGroup(
                id: String(response.id),
                name: response.name,
                inviteCode: response.inviteCode,
                creatorId: response.creatorId != nil ? String(response.creatorId!) : currentUserId,
                maxMembers: response.maxMembers ?? 6,
                createdAt: ISO8601DateFormatter().date(from: response.createdAt) ?? Date()
            )
            familyGroups.append(group)
            isLoading = false
            return group
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return nil
        }
    }

    func joinFamilyGroup(code: String) async -> Bool {
        isLoading = true
        error = nil

        do {
            let request = JoinFamilyGroupRequest(inviteCode: code)
            let response: FamilyGroupResponse = try await apiClient.request(
                endpoint: .joinFamilyGroup,
                method: "POST",
                body: request
            )
            let group = FamilyGroup(
                id: String(response.id),
                name: response.name,
                inviteCode: response.inviteCode,
                creatorId: response.creatorId != nil ? String(response.creatorId!) : "",
                maxMembers: response.maxMembers ?? 6,
                createdAt: ISO8601DateFormatter().date(from: response.createdAt) ?? Date()
            )
            if !familyGroups.contains(where: { $0.id == group.id }) {
                familyGroups.append(group)
            }
            isLoading = false
            return true
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return false
        }
    }

    func fetchFamilyGroups() async {
        do {
            let response: [FamilyGroupResponse] = try await apiClient.request(
                endpoint: .getFamilyGroups,
                method: "GET"
            )
            familyGroups = response.map { group in
                FamilyGroup(
                    id: String(group.id),
                    name: group.name,
                    inviteCode: group.inviteCode,
                    creatorId: group.creatorId != nil ? String(group.creatorId!) : "",
                    maxMembers: group.maxMembers ?? 6,
                    createdAt: ISO8601DateFormatter().date(from: group.createdAt) ?? Date()
                )
            }
        } catch {
            // Keep existing groups on error
        }
    }

    func leaveFamilyGroup(_ groupId: String) async -> Bool {
        guard let id = Int64(groupId) else { return false }

        isLoading = true
        error = nil

        do {
            let _: EmptyResponse = try await apiClient.request(
                endpoint: .leaveFamilyGroup(id),
                method: "DELETE"
            )
            familyGroups.removeAll { $0.id == groupId }
            isLoading = false
            return true
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return false
        }
    }
}
