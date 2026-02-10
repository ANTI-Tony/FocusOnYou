//
//  PoseDetailView.swift
//  FocusOnYou
//
//  Detailed view of a pose with usage option
//

import SwiftUI

struct PoseDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    let pose: Pose
    @State private var isFavorite: Bool
    @State private var showUsePoseSheet = false

    init(pose: Pose) {
        self.pose = pose
        self._isFavorite = State(initialValue: pose.isFavorite)
    }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Image Area
                ZStack(alignment: .topTrailing) {
                    // Placeholder for pose image
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color.appBackgroundSecondary, Color.appBackgroundTertiary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .aspectRatio(3/4, contentMode: .fit)
                        .overlay(
                            VStack(spacing: 16) {
                                Image(systemName: pose.category.icon)
                                    .font(.system(size: 80))
                                    .foregroundColor(.appTextTertiary)

                                Text(pose.name)
                                    .font(.appTitle2)
                                    .foregroundColor(.appTextSecondary)
                            }
                        )

                    // Close button
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    .padding(16)
                }

                // Details
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Title and Actions
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(pose.name)
                                    .font(.appTitle)
                                    .foregroundColor(.appTextPrimary)

                                HStack(spacing: 16) {
                                    // Category
                                    Label(pose.category.displayName, systemImage: pose.category.icon)
                                        .font(.appCaption)
                                        .foregroundColor(.appTextSecondary)

                                    // Difficulty
                                    HStack(spacing: 2) {
                                        ForEach(0..<5, id: \.self) { index in
                                            Image(systemName: index < pose.difficulty ? "star.fill" : "star")
                                                .font(.system(size: 10))
                                                .foregroundColor(index < pose.difficulty ? .tierT7 : .appTextTertiary)
                                        }
                                    }
                                }
                            }

                            Spacer()

                            // Favorite Button
                            Button(action: { isFavorite.toggle() }) {
                                Image(systemName: isFavorite ? "heart.fill" : "heart")
                                    .font(.system(size: 24))
                                    .foregroundColor(isFavorite ? .modelRole : .appTextSecondary)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                        // Description
                        if let description = pose.description {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("姿势说明")
                                    .font(.appHeadline)
                                    .foregroundColor(.appTextPrimary)

                                Text(description)
                                    .font(.appBody)
                                    .foregroundColor(.appTextSecondary)
                                    .lineSpacing(4)
                            }
                            .padding(.horizontal, 20)
                        }

                        // Tips
                        VStack(alignment: .leading, spacing: 12) {
                            Text("拍摄技巧")
                                .font(.appHeadline)
                                .foregroundColor(.appTextPrimary)

                            TipRow(icon: "camera", text: "使用低角度拍摄可以显得腿更长")
                            TipRow(icon: "sun.max", text: "自然光下效果最佳")
                            TipRow(icon: "person.fill", text: "引导模特放松肩膀")
                        }
                        .padding(.horizontal, 20)

                        // Similar Poses
                        VStack(alignment: .leading, spacing: 12) {
                            Text("相似姿势")
                                .font(.appHeadline)
                                .foregroundColor(.appTextPrimary)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(Pose.mockPoses.filter { $0.category == pose.category && $0.id != pose.id }.prefix(4)) { similarPose in
                                        SimilarPoseCard(pose: similarPose)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        Spacer(minLength: 100)
                    }
                }
            }

            // Bottom Action Button
            VStack {
                Spacer()

                Button(action: { showUsePoseSheet = true }) {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("使用此姿势拍摄")
                    }
                    .font(.appHeadline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(LinearGradient.appPrimaryGradient)
                    .cornerRadius(16)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                .background(
                    LinearGradient(
                        colors: [Color.appBackground.opacity(0), Color.appBackground],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 120)
                    .allowsHitTesting(false)
                )
            }
        }
        .sheet(isPresented: $showUsePoseSheet) {
            UsePoseSheet(pose: pose)
                .presentationDetents([.height(320)])
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - Tip Row
struct TipRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.appAccent)
                .frame(width: 32, height: 32)
                .background(Color.appAccent.opacity(0.15))
                .cornerRadius(8)

            Text(text)
                .font(.appSubheadline)
                .foregroundColor(.appTextSecondary)
        }
    }
}

// MARK: - Similar Pose Card
struct SimilarPoseCard: View {
    let pose: Pose

    var body: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appCard)
                .frame(width: 100, height: 130)
                .overlay(
                    Image(systemName: pose.category.icon)
                        .font(.system(size: 28))
                        .foregroundColor(.appTextTertiary)
                )

            Text(pose.name)
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
                .lineLimit(1)
                .frame(width: 100)
        }
    }
}

// MARK: - Use Pose Sheet
struct UsePoseSheet: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    let pose: Pose

    var body: some View {
        VStack(spacing: 24) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("使用姿势")
                        .font(.appTitle2)
                        .foregroundColor(.appTextPrimary)

                    Text(pose.name)
                        .font(.appSubheadline)
                        .foregroundColor(.appTextSecondary)
                }

                Spacer()

                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.appCard)
                    .frame(width: 60, height: 80)
                    .overlay(
                        Image(systemName: pose.category.icon)
                            .font(.system(size: 24))
                            .foregroundColor(.appTextTertiary)
                    )
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            // Options
            VStack(spacing: 12) {
                UsePoseOption(
                    icon: "person.fill",
                    title: "单人模式",
                    subtitle: "自己练习这个姿势",
                    color: .appAccent
                ) {
                    appState.selectedPose = pose
                    appState.startSession(mode: .solo)
                    dismiss()
                }

                UsePoseOption(
                    icon: "person.2.fill",
                    title: "远程指导",
                    subtitle: "发送给被拍者参考",
                    color: .photographerRole
                ) {
                    appState.selectedPose = pose
                    appState.startSession(mode: .remote)
                    dismiss()
                }
            }
            .padding(.horizontal, 20)

            Spacer()
        }
        .background(Color.appBackground)
    }
}

// MARK: - Use Pose Option
struct UsePoseOption: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
                    .frame(width: 44, height: 44)
                    .background(color.opacity(0.15))
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.appHeadline)
                        .foregroundColor(.appTextPrimary)

                    Text(subtitle)
                        .font(.appCaption)
                        .foregroundColor(.appTextSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.appTextTertiary)
            }
            .padding(16)
            .background(Color.appCard)
            .cornerRadius(16)
        }
    }
}

#Preview {
    PoseDetailView(pose: Pose.mockPoses[0])
        .environmentObject(AppState())
}
