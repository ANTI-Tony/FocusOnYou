//
//  ModelSessionView.swift
//  FocusOnYou
//
//  Model's view during a photography session
//

import SwiftUI

struct ModelSessionView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var sessionVM = SessionViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showPoseGuide = false
    @State private var currentPose: Pose?
    @State private var instruction: String?
    @State private var showFlash = false
    @State private var countdownValue: Int?
    @State private var showCapturedPhoto = false
    @State private var capturedScore: Int?

    var body: some View {
        ZStack {
            // Camera Preview (Model's camera)
            CameraPreviewPlaceholder()
                .ignoresSafeArea()

            VStack {
                // Top Bar
                topBar

                Spacer()

                // Pose Guide Overlay
                if showPoseGuide, let pose = currentPose {
                    PoseGuideOverlay(pose: pose, instruction: instruction)
                        .transition(.opacity)
                }

                Spacer()

                // Bottom Info
                bottomInfo
            }

            // Countdown Overlay
            if let countdown = countdownValue {
                CountdownOverlay(value: countdown)
            }

            // Flash Effect
            if showFlash {
                Color.white
                    .ignoresSafeArea()
                    .transition(.opacity)
            }

            // Captured Photo Result
            if showCapturedPhoto, let score = capturedScore {
                CaptureResultOverlay(score: score) {
                    showCapturedPhoto = false
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            // Simulate receiving commands
            simulateIncomingCommands()
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Leave Button
            IconButton(icon: "xmark", size: 44, backgroundColor: Color.black.opacity(0.5)) {
                appState.endSession()
            }

            Spacer()

            // Connection Status
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.appSuccess)
                    .frame(width: 8, height: 8)

                if let session = appState.currentSession {
                    Text("房间: \(session.roomCode)")
                        .font(.appCaption)
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.5))
            .cornerRadius(20)

            Spacer()

            // Switch Camera
            IconButton(icon: "arrow.triangle.2.circlepath.camera", size: 44, backgroundColor: Color.black.opacity(0.5)) {
                // Switch camera
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    // MARK: - Bottom Info
    private var bottomInfo: some View {
        VStack(spacing: 16) {
            // Photographer info
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.photographerRole)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text("摄")
                            .font(.appCaption)
                            .foregroundColor(.white)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("拍照者正在指导")
                        .font(.appSubheadline)
                        .foregroundColor(.white)

                    Text("等待拍摄指令...")
                        .font(.appCaption)
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer()

                // Voice indicator
                Image(systemName: "mic.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.appAccent)
                    .padding(12)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color.black.opacity(0.6))
        }
        .padding(.bottom, 40)
    }

    // MARK: - Simulate Commands
    private func simulateIncomingCommands() {
        // Simulate pose guide after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            currentPose = Pose.mockPoses.first
            instruction = "请保持这个姿势，放松肩膀"
            withAnimation {
                showPoseGuide = true
            }
        }

        // Simulate countdown after 5 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            startCountdown(3)
        }
    }

    private func startCountdown(_ seconds: Int) {
        countdownValue = seconds
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if let current = countdownValue, current > 1 {
                countdownValue = current - 1
            } else {
                countdownValue = nil
                timer.invalidate()
                simulateCapture()
            }
        }
    }

    private func simulateCapture() {
        // Flash effect
        withAnimation(.easeInOut(duration: 0.1)) {
            showFlash = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeInOut(duration: 0.1)) {
                showFlash = false
            }
        }

        // Show result after brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            capturedScore = Int.random(in: 75...95)
            withAnimation {
                showCapturedPhoto = true
            }
        }
    }
}

// MARK: - Camera Preview Placeholder
struct CameraPreviewPlaceholder: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.appBackgroundSecondary, Color.appBackgroundTertiary],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 16) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 60))
                    .foregroundColor(.appTextTertiary)

                Text("相机预览")
                    .font(.appSubheadline)
                    .foregroundColor(.appTextSecondary)
            }
        }
    }
}

// MARK: - Pose Guide Overlay
struct PoseGuideOverlay: View {
    let pose: Pose
    let instruction: String?

    var body: some View {
        VStack(spacing: 16) {
            // Pose Image Placeholder
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.6))
                .frame(width: 200, height: 260)
                .overlay(
                    VStack(spacing: 12) {
                        Image(systemName: pose.category.icon)
                            .font(.system(size: 48))
                            .foregroundColor(.appAccent)

                        Text(pose.name)
                            .font(.appHeadline)
                            .foregroundColor(.white)
                    }
                )

            // Instruction
            if let instruction = instruction {
                Text(instruction)
                    .font(.appSubheadline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 12)
                    .background(Color.appAccent.opacity(0.8))
                    .cornerRadius(12)
            }
        }
        .padding(20)
    }
}

// MARK: - Capture Result Overlay
struct CaptureResultOverlay: View {
    let score: Int
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()

            VStack(spacing: 32) {
                // Score
                VStack(spacing: 8) {
                    Text("\(score)")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundColor(scoreColor)

                    Text("AI 评分")
                        .font(.appSubheadline)
                        .foregroundColor(.appTextSecondary)
                }

                // Message
                Text(scoreMessage)
                    .font(.appHeadline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                // Continue Button
                Button(action: onDismiss) {
                    Text("继续拍摄")
                        .font(.appHeadline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(Color.appAccent)
                        .cornerRadius(25)
                }
            }
        }
        .transition(.opacity)
    }

    private var scoreColor: Color {
        if score >= 90 { return .tierT7 }
        if score >= 80 { return .appSuccess }
        if score >= 70 { return .appAccent }
        return .appWarning
    }

    private var scoreMessage: String {
        if score >= 90 { return "太棒了！完美的照片！" }
        if score >= 80 { return "很好！继续保持！" }
        if score >= 70 { return "不错，再调整一下会更好" }
        return "可以做得更好，再试试！"
    }
}

#Preview {
    ModelSessionView()
        .environmentObject(AppState())
}
