//
//  RemoteControlView.swift
//  FocusOnYou
//
//  Photographer's remote control panel during session
//

import SwiftUI

struct RemoteControlView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var sessionVM = SessionViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showPoseLibrary = false
    @State private var showDrawingCanvas = false
    @State private var countdownValue: Int? = nil
    @State private var isConnected = true

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                topBar

                // Remote Preview
                remotePreview

                // Control Panel
                controlPanel
            }

            // Countdown Overlay
            if let countdown = countdownValue {
                CountdownOverlay(value: countdown)
            }
        }
        .sheet(isPresented: $showPoseLibrary) {
            PoseLibrarySheet { pose in
                sessionVM.sendPoseGuidance(poseId: pose.id, instruction: pose.description)
                showPoseLibrary = false
            }
        }
        .sheet(isPresented: $showDrawingCanvas) {
            DrawingCanvasSheet()
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Close Button
            IconButton(icon: "xmark", size: 44, backgroundColor: Color.white.opacity(0.1)) {
                appState.endSession()
            }

            Spacer()

            // Connection Status
            HStack(spacing: 8) {
                Circle()
                    .fill(isConnected ? Color.appSuccess : Color.appError)
                    .frame(width: 8, height: 8)

                Text(isConnected ? "已连接" : "连接中...")
                    .font(.appCaption)
                    .foregroundColor(.white)

                if let session = appState.currentSession {
                    Text("房间: \(session.roomCode)")
                        .font(.appCaption)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)

            Spacer()

            // More Options
            IconButton(icon: "ellipsis", size: 44, backgroundColor: Color.white.opacity(0.1)) {
                // Show options
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    // MARK: - Remote Preview
    private var remotePreview: some View {
        GeometryReader { geo in
            ZStack {
                // Placeholder for WebRTC video
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.appBackgroundSecondary)
                    .overlay(
                        VStack(spacing: 16) {
                            if isConnected {
                                Image(systemName: "video.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(.appTextTertiary)

                                Text("被拍者画面")
                                    .font(.appSubheadline)
                                    .foregroundColor(.appTextSecondary)
                            } else {
                                ProgressView()
                                    .scaleEffect(1.5)
                                    .tint(.white)

                                Text("等待连接...")
                                    .font(.appSubheadline)
                                    .foregroundColor(.appTextSecondary)
                            }
                        }
                    )
                    .padding(20)

                // Pose Overlay (if selected)
                if let pose = appState.selectedPose {
                    VStack {
                        HStack {
                            Spacer()

                            HStack(spacing: 8) {
                                Image(systemName: pose.category.icon)
                                Text(pose.name)
                            }
                            .font(.appCaption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.appAccent.opacity(0.8))
                            .cornerRadius(12)
                            .padding(30)
                        }

                        Spacer()
                    }
                }
            }
        }
    }

    // MARK: - Control Panel
    private var controlPanel: some View {
        VStack(spacing: 20) {
            // Main Controls
            HStack(spacing: 24) {
                // Pose Guide
                ControlButton(
                    icon: "figure.stand",
                    title: "姿势",
                    color: .appAccent
                ) {
                    showPoseLibrary = true
                }

                // Drawing
                ControlButton(
                    icon: "pencil.tip",
                    title: "涂鸦",
                    color: .appSecondary
                ) {
                    showDrawingCanvas = true
                }

                // Capture
                VStack(spacing: 8) {
                    Button(action: capturePhoto) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 72, height: 72)

                            Circle()
                                .stroke(Color.white, lineWidth: 4)
                                .frame(width: 84, height: 84)
                        }
                    }

                    Text("拍摄")
                        .font(.appCaption)
                        .foregroundColor(.white)
                }

                // Voice Guide
                ControlButton(
                    icon: "mic.fill",
                    title: "语音",
                    color: .photographerRole
                ) {
                    // Toggle voice
                }

                // Settings
                ControlButton(
                    icon: "slider.horizontal.3",
                    title: "调整",
                    color: .appTextSecondary
                ) {
                    // Open settings
                }
            }

            // Countdown Options
            HStack(spacing: 16) {
                Text("倒计时:")
                    .font(.appCaption)
                    .foregroundColor(.appTextSecondary)

                ForEach([3, 5, 10], id: \.self) { seconds in
                    Button(action: { startCountdown(seconds) }) {
                        Text("\(seconds)秒")
                            .font(.appCaption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(16)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 20)

            // Quick Actions
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    QuickActionChip(icon: "face.smiling", text: "微笑") {
                        sessionVM.sendPoseGuidance(poseId: "smile", instruction: "请保持微笑")
                    }
                    QuickActionChip(icon: "hand.raised", text: "举手") {
                        sessionVM.sendPoseGuidance(poseId: "hand_up", instruction: "请举起手")
                    }
                    QuickActionChip(icon: "arrow.left", text: "向左") {
                        sessionVM.sendPoseGuidance(poseId: "move_left", instruction: "请向左移动一点")
                    }
                    QuickActionChip(icon: "arrow.right", text: "向右") {
                        sessionVM.sendPoseGuidance(poseId: "move_right", instruction: "请向右移动一点")
                    }
                    QuickActionChip(icon: "arrow.down", text: "蹲下") {
                        sessionVM.sendPoseGuidance(poseId: "squat", instruction: "请稍微蹲下")
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.vertical, 20)
        .background(Color.black.opacity(0.8))
    }

    // MARK: - Actions
    private func capturePhoto() {
        sessionVM.sendCaptureCommand()
    }

    private func startCountdown(_ seconds: Int) {
        sessionVM.sendCountdown(seconds)

        // Local countdown display
        countdownValue = seconds
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if let current = countdownValue, current > 1 {
                countdownValue = current - 1
            } else {
                countdownValue = nil
                timer.invalidate()
                capturePhoto()
            }
        }
    }
}

// MARK: - Control Button
struct ControlButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                    .frame(width: 56, height: 56)
                    .background(color.opacity(0.2))
                    .cornerRadius(16)

                Text(title)
                    .font(.appCaption)
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Quick Action Chip
struct QuickActionChip: View {
    let icon: String
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                Text(text)
                    .font(.appCaption)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.appAccent.opacity(0.3))
            .cornerRadius(20)
        }
    }
}

// MARK: - Countdown Overlay
struct CountdownOverlay: View {
    let value: Int

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            Text("\(value)")
                .font(.system(size: 120, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .appAccent, radius: 20)
        }
    }
}

// MARK: - Pose Library Sheet
struct PoseLibrarySheet: View {
    @Environment(\.dismiss) var dismiss
    let onSelect: (Pose) -> Void
    @State private var poses = Pose.mockPoses

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 12) {
                        ForEach(poses) { pose in
                            Button(action: { onSelect(pose) }) {
                                VStack(spacing: 8) {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.appCard)
                                        .aspectRatio(3/4, contentMode: .fit)
                                        .overlay(
                                            Image(systemName: pose.category.icon)
                                                .font(.system(size: 28))
                                                .foregroundColor(.appTextTertiary)
                                        )

                                    Text(pose.name)
                                        .font(.appCaption)
                                        .foregroundColor(.appTextSecondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("选择姿势")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Drawing Canvas Sheet
struct DrawingCanvasSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var lines: [[CGPoint]] = []
    @State private var currentLine: [CGPoint] = []
    @State private var selectedColor: Color = .appAccent

    let colors: [Color] = [.appAccent, .appError, .appSuccess, .appWarning, .white]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackgroundSecondary.ignoresSafeArea()

                // Canvas
                GeometryReader { geo in
                    ZStack {
                        // Drawing area (placeholder for remote video)
                        Rectangle()
                            .fill(Color.appCard)

                        // Drawn lines
                        ForEach(lines.indices, id: \.self) { index in
                            Path { path in
                                guard lines[index].count > 1 else { return }
                                path.move(to: lines[index][0])
                                for point in lines[index].dropFirst() {
                                    path.addLine(to: point)
                                }
                            }
                            .stroke(selectedColor, lineWidth: 3)
                        }

                        // Current line
                        Path { path in
                            guard currentLine.count > 1 else { return }
                            path.move(to: currentLine[0])
                            for point in currentLine.dropFirst() {
                                path.addLine(to: point)
                            }
                        }
                        .stroke(selectedColor, lineWidth: 3)
                    }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                currentLine.append(value.location)
                            }
                            .onEnded { _ in
                                lines.append(currentLine)
                                currentLine = []
                            }
                    )
                }
                .padding(20)

                // Color Picker
                VStack {
                    Spacer()

                    HStack(spacing: 16) {
                        ForEach(colors, id: \.self) { color in
                            Button(action: { selectedColor = color }) {
                                Circle()
                                    .fill(color)
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle()
                                            .stroke(selectedColor == color ? .white : .clear, lineWidth: 3)
                                    )
                            }
                        }

                        Spacer()

                        // Clear
                        Button(action: { lines = [] }) {
                            Image(systemName: "trash")
                                .font(.system(size: 20))
                                .foregroundColor(.appError)
                                .padding(10)
                                .background(Color.appCard)
                                .cornerRadius(10)
                        }
                    }
                    .padding(20)
                    .background(Color.black.opacity(0.6))
                }
            }
            .navigationTitle("涂鸦指导")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("发送") {
                        // Send drawing to model
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    RemoteControlView()
        .environmentObject(AppState())
}
