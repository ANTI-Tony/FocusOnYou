//
//  SessionSummaryView.swift
//  FocusOnYou
//
//  End-of-session summary with stats and photos
//

import SwiftUI

struct SessionSummaryView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let session: PhotoSession

    @State private var showShareSheet = false
    @State private var selectedPhotoIndex = 0

    // Mock data for summary
    private let photos: [(score: Int, thumbnail: String)] = [
        (92, "photo.fill"),
        (85, "photo.fill"),
        (78, "photo.fill"),
        (88, "photo.fill"),
        (95, "photo.fill"),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header Stats
                        headerStats

                        // Best Photo
                        bestPhotoSection

                        // All Photos
                        allPhotosSection

                        // Experience Earned
                        experienceSection

                        // Actions
                        actionsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("拍摄完成")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Text("完成")
                            .font(.appHeadline)
                            .foregroundColor(.appAccent)
                    }
                }
            }
        }
    }

    // MARK: - Header Stats
    private var headerStats: some View {
        HStack(spacing: 0) {
            SummaryStatItem(
                value: "\(photos.count)",
                label: "照片数",
                icon: "photo.stack"
            )

            SummaryStatItem(
                value: "\(averageScore)",
                label: "平均分",
                icon: "star.fill"
            )

            SummaryStatItem(
                value: session.formattedDuration ?? "5:32",
                label: "时长",
                icon: "clock"
            )

            SummaryStatItem(
                value: "+\(totalExp)",
                label: "经验值",
                icon: "arrow.up.circle.fill"
            )
        }
        .padding(.vertical, 20)
        .background(Color.appCard)
        .cornerRadius(16)
        .padding(.top, 16)
    }

    // MARK: - Best Photo Section
    private var bestPhotoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("最佳照片")
                    .font(.appHeadline)
                    .foregroundColor(.appTextPrimary)

                Spacer()

                Label("\(bestScore)分", systemImage: "star.fill")
                    .font(.appCaption)
                    .foregroundColor(.tierT7)
            }

            // Best photo preview
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.appCard)
                    .aspectRatio(3/4, contentMode: .fit)
                    .overlay(
                        Image(systemName: "photo.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.appTextTertiary)
                    )

                // Score badge
                Text("\(bestScore)")
                    .font(.appTitle)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.tierT7)
                    .cornerRadius(12)
                    .padding(16)
            }
        }
    }

    // MARK: - All Photos Section
    private var allPhotosSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("全部照片")
                .font(.appHeadline)
                .foregroundColor(.appTextPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(photos.indices, id: \.self) { index in
                        SummaryPhotoThumbnail(
                            score: photos[index].score,
                            isSelected: selectedPhotoIndex == index
                        ) {
                            selectedPhotoIndex = index
                        }
                    }
                }
            }
        }
    }

    // MARK: - Experience Section
    private var experienceSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("获得经验值")
                        .font(.appHeadline)
                        .foregroundColor(.appTextPrimary)

                    Text("基于本次拍摄表现")
                        .font(.appCaption)
                        .foregroundColor(.appTextSecondary)
                }

                Spacer()

                Text("+\(totalExp) EXP")
                    .font(.appTitle2)
                    .foregroundColor(.appAccent)
            }

            // Experience breakdown
            VStack(spacing: 8) {
                ExpBreakdownRow(label: "完成拍摄", value: 50)
                ExpBreakdownRow(label: "照片数量 x\(photos.count)", value: photos.count * 10)
                ExpBreakdownRow(label: "高分奖励", value: highScoreBonus)
            }
            .padding(16)
            .background(Color.appCard)
            .cornerRadius(12)
        }
    }

    // MARK: - Actions Section
    private var actionsSection: some View {
        VStack(spacing: 12) {
            // Share
            Button(action: { showShareSheet = true }) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("分享照片")
                }
                .font(.appHeadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(LinearGradient.appPrimaryGradient)
                .cornerRadius(16)
            }

            // View Gallery
            NavigationLink(destination: PhotoGalleryView(sessionId: session.id)) {
                HStack {
                    Image(systemName: "photo.on.rectangle")
                    Text("查看相册")
                }
                .font(.appHeadline)
                .foregroundColor(.appAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.appCard)
                .cornerRadius(16)
            }
        }
    }

    // MARK: - Computed Properties
    private var averageScore: Int {
        guard !photos.isEmpty else { return 0 }
        return photos.reduce(0) { $0 + $1.score } / photos.count
    }

    private var bestScore: Int {
        photos.max(by: { $0.score < $1.score })?.score ?? 0
    }

    private var totalExp: Int {
        50 + (photos.count * 10) + highScoreBonus
    }

    private var highScoreBonus: Int {
        photos.filter { $0.score >= 90 }.count * 20
    }
}

// MARK: - Summary Stat Item
struct SummaryStatItem: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.appAccent)

            Text(value)
                .font(.appTitle2)
                .foregroundColor(.appTextPrimary)

            Text(label)
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Summary Photo Thumbnail
struct SummaryPhotoThumbnail: View {
    let score: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.appCard)
                    .frame(width: 80, height: 100)
                    .overlay(
                        Image(systemName: "photo.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.appTextTertiary)
                    )

                Text("\(score)")
                    .font(.appCaption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(scoreColor)
                    .cornerRadius(8)
                    .padding(.bottom, 6)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.appAccent : .clear, lineWidth: 2)
            )
        }
    }

    private var scoreColor: Color {
        if score >= 90 { return .tierT7 }
        if score >= 80 { return .appSuccess }
        return .appAccent
    }
}

// MARK: - Exp Breakdown Row
struct ExpBreakdownRow: View {
    let label: String
    let value: Int

    var body: some View {
        HStack {
            Text(label)
                .font(.appSubheadline)
                .foregroundColor(.appTextSecondary)

            Spacer()

            Text("+\(value)")
                .font(.appSubheadline)
                .foregroundColor(.appAccent)
        }
    }
}

#Preview {
    SessionSummaryView(session: PhotoSession(photographerId: "1", mode: .solo))
        .environmentObject(AppState())
}
