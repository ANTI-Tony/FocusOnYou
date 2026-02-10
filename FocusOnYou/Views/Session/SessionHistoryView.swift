//
//  SessionHistoryView.swift
//  FocusOnYou
//
//  Session history list view
//

import SwiftUI

struct SessionHistoryView: View {
    @StateObject private var viewModel = SessionViewModel()
    @State private var selectedSession: PhotoSession?

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.2)
            } else if viewModel.sessionHistory.isEmpty {
                emptyState
            } else {
                sessionList
            }
        }
        .navigationTitle("拍摄记录")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadSessionHistory(userId: "")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "camera.on.rectangle")
                .font(.system(size: 64))
                .foregroundColor(.appTextTertiary)

            Text("还没有拍摄记录")
                .font(.appTitle3)
                .foregroundColor(.appTextSecondary)

            Text("开始你的第一次拍摄吧")
                .font(.appCaption)
                .foregroundColor(.appTextTertiary)
        }
    }

    private var sessionList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.sessionHistory) { session in
                    NavigationLink(destination: PhotoGalleryView(sessionId: session.id)) {
                        SessionCard(session: session)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }
}

// MARK: - Session Card
struct SessionCard: View {
    let session: PhotoSession

    var body: some View {
        HStack(spacing: 16) {
            // Thumbnail placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.appCard)
                    .frame(width: 72, height: 72)

                Image(systemName: "photo.stack")
                    .font(.system(size: 24))
                    .foregroundColor(.appTextTertiary)

                // Photo count badge
                VStack {
                    HStack {
                        Spacer()
                        Text("\(session.totalPhotos)")
                            .font(.appCaption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.appAccent)
                            .cornerRadius(8)
                            .offset(x: 4, y: -4)
                    }
                    Spacer()
                }
            }
            .frame(width: 72, height: 72)

            // Session info
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(session.mode.displayName)
                        .font(.appHeadline)
                        .foregroundColor(.appTextPrimary)

                    Spacer()

                    if let score = session.avgScore {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                            Text(String(format: "%.1f", score))
                                .font(.appCaption)
                        }
                        .foregroundColor(.tierT7)
                    }
                }

                Text(formatDate(session.createdAt))
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)

                HStack(spacing: 12) {
                    Label("\(session.totalPhotos) 张", systemImage: "photo")
                    if let duration = session.formattedDuration {
                        Label(duration, systemImage: "clock")
                    }
                }
                .font(.appCaption)
                .foregroundColor(.appTextTertiary)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.appTextTertiary)
        }
        .padding(12)
        .background(Color.appCard)
        .cornerRadius(16)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")

        if Calendar.current.isDateInToday(date) {
            formatter.dateFormat = "今天 HH:mm"
        } else if Calendar.current.isDateInYesterday(date) {
            formatter.dateFormat = "昨天 HH:mm"
        } else {
            formatter.dateFormat = "MM月dd日 HH:mm"
        }

        return formatter.string(from: date)
    }
}

#Preview {
    NavigationStack {
        SessionHistoryView()
    }
}
