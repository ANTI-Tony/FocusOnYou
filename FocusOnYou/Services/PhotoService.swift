//
//  PhotoService.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation
import Combine
import SwiftUI

// MARK: - Photo Service
@MainActor
class PhotoService: ObservableObject {
    static let shared = PhotoService()

    @Published var allPhotos: [Photo] = []
    @Published var sessionPhotos: [String: [Photo]] = [:]
    @Published var isLoading = false
    @Published var error: String?

    private let apiClient = APIClient.shared

    private init() {}

    // MARK: - Fetch Session Photos
    func fetchPhotos(sessionId: String) async -> [Photo] {
        isLoading = true
        error = nil

        guard let id = Int64(sessionId) else {
            isLoading = false
            return []
        }

        do {
            let response: [PhotoResponse] = try await apiClient.request(
                endpoint: .sessionPhotos(id),
                method: "GET"
            )

            let photos = response.map { $0.toPhoto(photographerId: "", modelId: nil) }
            sessionPhotos[sessionId] = photos
            isLoading = false
            return photos
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            // Return cached or empty
            return sessionPhotos[sessionId] ?? []
        }
    }

    // MARK: - Fetch All Photos (History)
    func fetchPhotoHistory(page: Int = 0, size: Int = 20) async {
        isLoading = true
        error = nil

        do {
            let response: [PhotoResponse] = try await apiClient.request(
                endpoint: .photoHistory,
                method: "GET"
            )

            allPhotos = response.map { $0.toPhoto(photographerId: "", modelId: nil) }
        } catch {
            self.error = error.localizedDescription
            // Keep existing photos on error
        }

        isLoading = false
    }

    // MARK: - Upload Photo
    func uploadPhoto(
        imageData: Data,
        sessionId: String,
        scores: PhotoScores
    ) async -> Photo? {
        isLoading = true
        error = nil

        do {
            let photo = try await apiClient.uploadPhoto(
                imageData,
                sessionId: sessionId,
                score: scores.totalScore
            )

            // Add to session photos
            if var photos = sessionPhotos[sessionId] {
                photos.append(photo)
                sessionPhotos[sessionId] = photos
            } else {
                sessionPhotos[sessionId] = [photo]
            }

            allPhotos.append(photo)
            isLoading = false
            return photo
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            return nil
        }
    }

    // MARK: - Rate Photo
    func ratePhoto(photoId: String, rating: Int) async -> Bool {
        guard let id = Int64(photoId) else { return false }

        do {
            let request = RatePhotoRequest(rating: rating)
            let _: PhotoResponse = try await apiClient.request(
                endpoint: .ratePhoto(id),
                method: "POST",
                body: request
            )
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }

    // MARK: - Get Photos by Date
    func getPhotosByDate() -> [(Date, [Photo])] {
        let calendar = Calendar.current
        var grouped: [Date: [Photo]] = [:]

        for photo in allPhotos {
            let day = calendar.startOfDay(for: photo.createdAt)
            if grouped[day] != nil {
                grouped[day]?.append(photo)
            } else {
                grouped[day] = [photo]
            }
        }

        return grouped.sorted { $0.key > $1.key }
    }

    // MARK: - Get Recent Photos
    func getRecentPhotos(limit: Int = 10) -> [Photo] {
        Array(allPhotos.sorted { $0.createdAt > $1.createdAt }.prefix(limit))
    }

    // MARK: - Get Best Photos
    func getBestPhotos(limit: Int = 10) -> [Photo] {
        allPhotos
            .filter { $0.totalScore != nil }
            .sorted { ($0.totalScore ?? 0) > ($1.totalScore ?? 0) }
            .prefix(limit)
            .map { $0 }
    }
}

// MARK: - Photo Scores
struct PhotoScores {
    var poseScore: Double
    var lightScore: Double
    var compositionScore: Double
    var faceScore: Double

    var totalScore: Double {
        (poseScore + lightScore + compositionScore + faceScore) / 4.0
    }
}
