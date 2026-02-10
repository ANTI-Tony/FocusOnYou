//
//  SessionViewModel.swift
//  FocusOnYou
//
//  Session management ViewModel
//

import Foundation
import Combine

@MainActor
class SessionViewModel: ObservableObject {
    @Published var currentSession: PhotoSession?
    @Published var sessionHistory: [PhotoSession] = []
    @Published var sessionPhotos: [Photo] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let apiClient = APIClient.shared
    private let webRTCManager = WebRTCManager()
    private let signalingClient = SignalingClient()

    // MARK: - Session CRUD

    func createSession(mode: SessionMode, userId: String) async -> PhotoSession? {
        isLoading = true
        defer { isLoading = false }

        // Create local session first
        let session = PhotoSession(
            photographerId: userId,
            mode: mode
        )
        currentSession = session

        // Try to create on server
        do {
            let request = CreateSessionRequest(mode: mode == .solo ? "SOLO" : "COUPLE")
            let response: SessionResponse = try await apiClient.request(
                endpoint: .createSession,
                method: "POST",
                body: request
            )

            let serverSession = response.toPhotoSession()
            currentSession = serverSession
            return serverSession
        } catch {
            // Use local session if server fails
            return session
        }
    }

    func joinSession(roomCode: String, userId: String) async -> Bool {
        isLoading = true
        defer { isLoading = false }

        do {
            let response: SessionResponse = try await apiClient.request(
                endpoint: .joinSession(roomCode),
                method: "POST"
            )

            currentSession = response.toPhotoSession()
            return true
        } catch {
            errorMessage = "加入失败，请检查房间码"
            return false
        }
    }

    func endSession() async {
        guard let session = currentSession else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let sessionId = Int64(session.id) ?? 0
            let _: SessionResponse = try await apiClient.request(
                endpoint: .endSession(sessionId),
                method: "POST"
            )
        } catch {
            // Ignore error
        }

        currentSession = nil
        sessionPhotos = []
    }

    // MARK: - Session History

    func loadSessionHistory(userId: String, page: Int = 0) async {
        isLoading = true
        defer { isLoading = false }

        do {
            let response: [SessionResponse] = try await apiClient.request(
                endpoint: .sessionHistory,
                method: "GET"
            )

            sessionHistory = response.map { $0.toPhotoSession() }
        } catch {
            // Use mock data if server fails
            sessionHistory = []
        }
    }

    // MARK: - Photos

    func loadSessionPhotos(sessionId: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            let id = Int64(sessionId) ?? 0
            let response: [PhotoResponse] = try await apiClient.request(
                endpoint: .sessionPhotos(id),
                method: "GET"
            )

            sessionPhotos = response.map { $0.toPhoto(photographerId: "", modelId: nil) }
        } catch {
            sessionPhotos = []
        }
    }

    // MARK: - WebRTC Connection

    func connectToSession(roomCode: String, role: UserRole, sessionId: Int64, token: String) {
        webRTCManager.connect(
            roomCode: roomCode,
            role: role.rawValue.uppercased(),
            sessionId: sessionId,
            token: token
        )
    }

    func disconnectFromSession() {
        webRTCManager.disconnect()
    }

    // MARK: - Remote Commands

    func sendCaptureCommand() {
        webRTCManager.sendCaptureCommand("capture")
    }

    func sendCountdown(_ seconds: Int) {
        webRTCManager.sendCaptureCommand("countdown_\(seconds)")
    }

    func sendPoseGuidance(poseId: String, instruction: String?) {
        webRTCManager.sendPoseGuidance(poseId: poseId, instruction: instruction, imageUrl: nil)
    }

    func switchRole(to role: UserRole) {
        webRTCManager.switchRole(to: role.rawValue.uppercased())
    }
}
