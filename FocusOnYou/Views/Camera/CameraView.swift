//
//  CameraView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI

struct CameraView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var cameraManager = CameraManager()
    @State private var showPoseOverlay = false
    @State private var showSettings = false
    @State private var showCapturedPhoto = false

    var body: some View {
        ZStack {
            // Camera Preview
            CameraPreviewView(session: cameraManager.session)
                .ignoresSafeArea()
                .gesture(
                    MagnificationGesture()
                        .onChanged { value in
                            let newZoom = cameraManager.zoomFactor * value
                            cameraManager.setZoom(newZoom)
                        }
                )
                .gesture(
                    TapGesture(count: 2)
                        .onEnded {
                            cameraManager.switchCamera()
                        }
                )

            // Overlay
            VStack {
                // Top Bar
                topBar

                Spacer()

                // Bottom Controls
                bottomControls
            }

            // Focus Indicator
            if let point = cameraManager.focusPoint {
                FocusIndicator()
                    .position(x: point.x * UIScreen.main.bounds.width,
                              y: point.y * UIScreen.main.bounds.height)
            }

            // Captured Photo Preview
            if showCapturedPhoto, let image = cameraManager.capturedImage {
                CapturedPhotoView(image: image, isShowing: $showCapturedPhoto)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            cameraManager.startSession()
        }
        .onDisappear {
            cameraManager.stopSession()
        }
        .onChange(of: cameraManager.capturedImage) { _, newValue in
            if newValue != nil {
                showCapturedPhoto = true
            }
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Close Button
            IconButton(icon: "xmark", size: 44, backgroundColor: Color.black.opacity(0.5)) {
                appState.endSession()
            }

            Spacer()

            // Room Code (if in session)
            if let session = appState.currentSession {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.appSuccess)
                        .frame(width: 8, height: 8)

                    Text(session.roomCode)
                        .font(.appHeadline)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.black.opacity(0.5))
                .cornerRadius(20)
            }

            Spacer()

            // Flash Toggle
            IconButton(
                icon: cameraManager.isFlashOn ? "bolt.fill" : "bolt.slash",
                size: 44,
                color: cameraManager.isFlashOn ? .appWarning : .white,
                backgroundColor: Color.black.opacity(0.5)
            ) {
                cameraManager.toggleFlash()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    // MARK: - Bottom Controls
    private var bottomControls: some View {
        VStack(spacing: 24) {
            // Zoom Slider
            ZoomSlider(value: $cameraManager.zoomFactor, range: 1...10) { newValue in
                cameraManager.setZoom(newValue)
            }

            // Main Controls
            HStack(spacing: 40) {
                // Gallery Button
                IconButton(icon: "photo.on.rectangle", size: 50, backgroundColor: Color.black.opacity(0.5)) {
                    // Open gallery
                }

                // Capture Button
                CaptureButton {
                    cameraManager.capturePhoto()
                }

                // Switch Camera
                IconButton(icon: "arrow.triangle.2.circlepath.camera", size: 50, backgroundColor: Color.black.opacity(0.5)) {
                    cameraManager.switchCamera()
                }
            }

            // Secondary Controls
            HStack(spacing: 16) {
                ControlPill(icon: "figure.stand", title: "姿势") {
                    showPoseOverlay.toggle()
                }

                ControlPill(icon: "slider.horizontal.3", title: "调整") {
                    showSettings.toggle()
                }

                ControlPill(icon: "sparkles", title: "AI") {
                    // AI analysis
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 40)
    }
}

// MARK: - Focus Indicator
struct FocusIndicator: View {
    @State private var scale: CGFloat = 1.5
    @State private var opacity: Double = 1.0

    var body: some View {
        Circle()
            .stroke(Color.appAccent, lineWidth: 2)
            .frame(width: 70, height: 70)
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeOut(duration: 0.3)) {
                    scale = 1.0
                }
                withAnimation(.easeOut(duration: 0.5).delay(0.5)) {
                    opacity = 0
                }
            }
    }
}

// MARK: - Zoom Slider
struct ZoomSlider: View {
    @Binding var value: CGFloat
    let range: ClosedRange<CGFloat>
    let onChange: (CGFloat) -> Void

    var body: some View {
        HStack(spacing: 16) {
            Text("1x")
                .font(.appCaption)
                .foregroundColor(.white)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.3))
                        .frame(height: 4)

                    Capsule()
                        .fill(Color.white)
                        .frame(width: geometry.size.width * progress, height: 4)

                    Circle()
                        .fill(Color.white)
                        .frame(width: 16, height: 16)
                        .offset(x: geometry.size.width * progress - 8)
                        .gesture(
                            DragGesture()
                                .onChanged { gesture in
                                    let newValue = range.lowerBound + (range.upperBound - range.lowerBound) * CGFloat(gesture.location.x / geometry.size.width)
                                    value = min(max(newValue, range.lowerBound), range.upperBound)
                                    onChange(value)
                                }
                        )
                }
            }
            .frame(height: 16)

            Text("\(Int(range.upperBound))x")
                .font(.appCaption)
                .foregroundColor(.white)
        }
        .padding(.horizontal, 40)
    }

    private var progress: CGFloat {
        (value - range.lowerBound) / (range.upperBound - range.lowerBound)
    }
}

// MARK: - Capture Button
struct CaptureButton: View {
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                isPressed = true
            }
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                    isPressed = false
                }
            }
        }) {
            ZStack {
                Circle()
                    .stroke(Color.white, lineWidth: 4)
                    .frame(width: 75, height: 75)

                Circle()
                    .fill(Color.white)
                    .frame(width: 63, height: 63)
                    .scaleEffect(isPressed ? 0.9 : 1.0)
            }
        }
    }
}

// MARK: - Control Pill
struct ControlPill: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                Text(title)
                    .font(.appCaption)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.5))
            .cornerRadius(20)
        }
    }
}

// MARK: - Captured Photo View
struct CapturedPhotoView: View {
    let image: UIImage
    @Binding var isShowing: Bool
    @State private var score: Int = 0
    @State private var showScore = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Image
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(16)
                    .padding(.horizontal, 20)

                // Score (if available)
                if showScore {
                    ScoreView(score: score)
                        .transition(.scale.combined(with: .opacity))
                }

                // Actions
                HStack(spacing: 40) {
                    VStack(spacing: 8) {
                        IconButton(icon: "trash", size: 56, color: .appError, backgroundColor: Color.appCard) {
                            isShowing = false
                        }
                        Text("删除")
                            .font(.appCaption)
                            .foregroundColor(.appTextSecondary)
                    }

                    VStack(spacing: 8) {
                        IconButton(icon: "square.and.arrow.down", size: 56, color: .appSuccess, backgroundColor: Color.appCard) {
                            // Save to photos
                            isShowing = false
                        }
                        Text("保存")
                            .font(.appCaption)
                            .foregroundColor(.appTextSecondary)
                    }

                    VStack(spacing: 8) {
                        IconButton(icon: "square.and.arrow.up", size: 56, color: .appAccent, backgroundColor: Color.appCard) {
                            // Share
                        }
                        Text("分享")
                            .font(.appCaption)
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
        }
        .onAppear {
            // Simulate AI scoring
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                score = Int.random(in: 70...95)
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    showScore = true
                }
            }
        }
    }
}

// MARK: - Score View
struct ScoreView: View {
    let score: Int

    var body: some View {
        VStack(spacing: 8) {
            Text("\(score)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(scoreColor)

            Text("AI 评分")
                .font(.appCaption)
                .foregroundColor(.appTextSecondary)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 16)
        .background(Color.appCard)
        .cornerRadius(16)
    }

    private var scoreColor: Color {
        if score >= 90 { return .tierT7 }
        if score >= 80 { return .appSuccess }
        if score >= 70 { return .appAccent }
        return .appWarning
    }
}

#Preview {
    CameraView()
        .environmentObject(AppState())
}
