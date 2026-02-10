//
//  PhotoGalleryView.swift
//  FocusOnYou
//
//  Photo gallery view for viewing session photos
//

import SwiftUI

struct PhotoGalleryView: View {
    @StateObject private var viewModel = SessionViewModel()
    @State private var selectedPhoto: Photo?
    @State private var showPhotoDetail = false

    let sessionId: String?

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.2)
            } else if viewModel.sessionPhotos.isEmpty {
                emptyState
            } else {
                photoGrid
            }
        }
        .navigationTitle("相册")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if let sessionId = sessionId {
                await viewModel.loadSessionPhotos(sessionId: sessionId)
            }
        }
        .sheet(isPresented: $showPhotoDetail) {
            if let photo = selectedPhoto {
                PhotoDetailView(photo: photo)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 64))
                .foregroundColor(.appTextTertiary)

            Text("还没有照片")
                .font(.appTitle3)
                .foregroundColor(.appTextSecondary)

            Text("开始拍摄，记录美好瞬间")
                .font(.appCaption)
                .foregroundColor(.appTextTertiary)
        }
    }

    private var photoGrid: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 2),
                GridItem(.flexible(), spacing: 2),
                GridItem(.flexible(), spacing: 2)
            ], spacing: 2) {
                ForEach(viewModel.sessionPhotos) { photo in
                    PhotoThumbnail(photo: photo) {
                        selectedPhoto = photo
                        showPhotoDetail = true
                    }
                }
            }
            .padding(.bottom, 100)
        }
    }
}

// MARK: - Photo Thumbnail
struct PhotoThumbnail: View {
    let photo: Photo
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            GeometryReader { geo in
                ZStack {
                    Color.appCard

                    // Placeholder - in real app, load from URL
                    Image(systemName: "photo")
                        .font(.system(size: 24))
                        .foregroundColor(.appTextTertiary)

                    // Score badge
                    if let score = photo.totalScore {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                ScoreBadge(score: score)
                                    .padding(4)
                            }
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.width)
            }
            .aspectRatio(1, contentMode: .fit)
        }
    }
}

// MARK: - Score Badge
struct ScoreBadge: View {
    let score: Double

    var body: some View {
        Text(String(format: "%.0f", score))
            .font(.appCaption2)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(scoreColor)
            .cornerRadius(4)
    }

    private var scoreColor: Color {
        switch score {
        case 90...100: return .tierT7
        case 80..<90: return .tierT5
        case 70..<80: return .appAccent
        case 60..<70: return .appSecondary
        default: return .appTextSecondary
        }
    }
}

// MARK: - Photo Detail View
struct PhotoDetailView: View {
    let photo: Photo
    @Environment(\.dismiss) var dismiss
    @State private var userRating: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Photo
                    ZStack {
                        Color.appCard

                        Image(systemName: "photo.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.appTextTertiary)
                    }
                    .aspectRatio(3/4, contentMode: .fit)

                    // Score Details
                    ScrollView {
                        VStack(spacing: 20) {
                            // Overall Score
                            if let score = photo.totalScore {
                                VStack(spacing: 8) {
                                    Text(String(format: "%.0f", score))
                                        .font(.system(size: 48, weight: .bold))
                                        .foregroundColor(.appAccent)

                                    Text("综合评分")
                                        .font(.appCaption)
                                        .foregroundColor(.appTextSecondary)
                                }
                                .padding(.top, 20)
                            }

                            // Score Breakdown
                            VStack(spacing: 12) {
                                ForEach(photo.scoreBreakdown, id: \.0) { item in
                                    ScoreRow(
                                        icon: item.2,
                                        label: item.0,
                                        score: item.1
                                    )
                                }
                            }
                            .padding(.horizontal, 20)

                            // Rating (for model)
                            VStack(spacing: 12) {
                                Text("为这张照片评分")
                                    .font(.appSubheadline)
                                    .foregroundColor(.appTextSecondary)

                                HStack(spacing: 12) {
                                    ForEach(1...5, id: \.self) { star in
                                        Button(action: { userRating = star }) {
                                            Image(systemName: star <= userRating ? "star.fill" : "star")
                                                .font(.system(size: 28))
                                                .foregroundColor(star <= userRating ? .tierT7 : .appTextTertiary)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 20)

                            // EXP Earned
                            if photo.expEarned > 0 {
                                HStack {
                                    Image(systemName: "arrow.up.circle.fill")
                                        .foregroundColor(.appAccent)
                                    Text("+\(photo.expEarned) EXP")
                                        .font(.appHeadline)
                                        .foregroundColor(.appAccent)
                                }
                                .padding()
                                .background(Color.appAccent.opacity(0.1))
                                .cornerRadius(12)
                            }

                            Spacer(minLength: 40)
                        }
                    }
                    .background(Color.appBackground)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
}

// MARK: - Score Row
struct ScoreRow: View {
    let icon: String
    let label: String
    let score: Double

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.appAccent)
                .frame(width: 24)

            Text(label)
                .font(.appSubheadline)
                .foregroundColor(.appTextPrimary)

            Spacer()

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.appCard)
                        .frame(height: 6)

                    Capsule()
                        .fill(scoreColor)
                        .frame(width: geo.size.width * CGFloat(score / 100), height: 6)
                }
            }
            .frame(width: 100, height: 6)

            Text(String(format: "%.0f", score))
                .font(.appCaption)
                .fontWeight(.semibold)
                .foregroundColor(.appTextPrimary)
                .frame(width: 30, alignment: .trailing)
        }
        .padding(.vertical, 8)
    }

    private var scoreColor: Color {
        switch score {
        case 80...100: return .appAccent
        case 60..<80: return .appSecondary
        default: return .appTextSecondary
        }
    }
}

#Preview {
    NavigationStack {
        PhotoGalleryView(sessionId: nil)
    }
}
