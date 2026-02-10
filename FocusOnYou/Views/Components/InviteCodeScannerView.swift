//
//  InviteCodeScannerView.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import SwiftUI
import AVFoundation
import Combine

// MARK: - Invite Code Scanner View
struct InviteCodeScannerView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = InviteCodeScannerViewModel()

    let onCodeScanned: (String) -> Void
    let title: String
    let subtitle: String
    let accentColor: Color

    init(
        title: String = "扫描二维码",
        subtitle: String = "将二维码对准框内即可自动扫描",
        accentColor: Color = .appAccent,
        onCodeScanned: @escaping (String) -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.accentColor = accentColor
        self.onCodeScanned = onCodeScanned
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Camera Preview
            InviteScannerCameraPreview(session: viewModel.captureSession)
                .ignoresSafeArea()

            // Overlay
            scanOverlay

            // Top Bar
            VStack {
                topBar
                Spacer()
            }

            // Bottom Info
            VStack {
                Spacer()
                bottomInfo
            }
        }
        .onAppear {
            viewModel.startScanning()
        }
        .onDisappear {
            viewModel.stopScanning()
        }
        .onChange(of: viewModel.scannedCode) { _, newValue in
            if let code = newValue {
                // Haptic feedback
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)

                onCodeScanned(code)
                dismiss()
            }
        }
        .alert("相机权限", isPresented: $viewModel.showPermissionAlert) {
            Button("取消", role: .cancel) {
                dismiss()
            }
            Button("去设置") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("请在设置中允许访问相机以扫描二维码")
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }

            Spacer()

            // Flash toggle
            Button(action: { viewModel.toggleFlash() }) {
                Image(systemName: viewModel.isFlashOn ? "bolt.fill" : "bolt.slash")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(viewModel.isFlashOn ? .yellow : .white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
    }

    // MARK: - Scan Overlay
    private var scanOverlay: some View {
        GeometryReader { geometry in
            let scanSize: CGFloat = min(geometry.size.width * 0.7, 280)
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2 - 40

            ZStack {
                // Dark overlay with cutout
                Rectangle()
                    .fill(Color.black.opacity(0.5))
                    .mask(
                        ZStack {
                            Rectangle()
                                .fill(Color.white)
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.black)
                                .frame(width: scanSize, height: scanSize)
                                .position(x: centerX, y: centerY)
                        }
                        .compositingGroup()
                        .luminanceToAlpha()
                    )

                // Scan frame corners
                InviteScanFrameCorners(size: scanSize, color: accentColor)
                    .position(x: centerX, y: centerY)

                // Animated scan line
                if viewModel.isScanning {
                    InviteScanLine(size: scanSize, color: accentColor)
                        .position(x: centerX, y: centerY)
                }
            }
        }
    }

    // MARK: - Bottom Info
    private var bottomInfo: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.appTitle3)
                .foregroundColor(.white)

            Text(subtitle)
                .font(.appSubheadline)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
        .padding(.bottom, 120)
    }
}

// MARK: - Scan Frame Corners
struct InviteScanFrameCorners: View {
    let size: CGFloat
    let color: Color
    let cornerLength: CGFloat = 30
    let lineWidth: CGFloat = 4

    var body: some View {
        ZStack {
            // Top Left
            VStack(alignment: .leading, spacing: 0) {
                Rectangle()
                    .fill(color)
                    .frame(width: cornerLength, height: lineWidth)
                Rectangle()
                    .fill(color)
                    .frame(width: lineWidth, height: cornerLength)
            }
            .offset(x: -size/2 + lineWidth/2, y: -size/2 + lineWidth/2)

            // Top Right
            VStack(alignment: .trailing, spacing: 0) {
                Rectangle()
                    .fill(color)
                    .frame(width: cornerLength, height: lineWidth)
                HStack {
                    Spacer()
                    Rectangle()
                        .fill(color)
                        .frame(width: lineWidth, height: cornerLength)
                }
            }
            .offset(x: size/2 - lineWidth/2, y: -size/2 + lineWidth/2)

            // Bottom Left
            VStack(alignment: .leading, spacing: 0) {
                Rectangle()
                    .fill(color)
                    .frame(width: lineWidth, height: cornerLength)
                Rectangle()
                    .fill(color)
                    .frame(width: cornerLength, height: lineWidth)
            }
            .offset(x: -size/2 + lineWidth/2, y: size/2 - lineWidth/2)

            // Bottom Right
            VStack(alignment: .trailing, spacing: 0) {
                HStack {
                    Spacer()
                    Rectangle()
                        .fill(color)
                        .frame(width: lineWidth, height: cornerLength)
                }
                Rectangle()
                    .fill(color)
                    .frame(width: cornerLength, height: lineWidth)
            }
            .offset(x: size/2 - lineWidth/2, y: size/2 - lineWidth/2)
        }
    }
}

// MARK: - Scan Line Animation
struct InviteScanLine: View {
    let size: CGFloat
    let color: Color
    @State private var offset: CGFloat = -1

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [color.opacity(0), color, color.opacity(0)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: size - 40, height: 2)
            .offset(y: offset * (size/2 - 20))
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 2)
                    .repeatForever(autoreverses: true)
                ) {
                    offset = 1
                }
            }
    }
}

// MARK: - Camera Preview View
struct InviteScannerCameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)

        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)

        context.coordinator.previewLayer = previewLayer

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.previewLayer?.frame = uiView.bounds
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        var previewLayer: AVCaptureVideoPreviewLayer?
    }
}

// MARK: - Invite Code Scanner ViewModel
@MainActor
class InviteCodeScannerViewModel: NSObject, ObservableObject {
    @Published var scannedCode: String?
    @Published var isScanning = false
    @Published var isFlashOn = false
    @Published var showPermissionAlert = false

    let captureSession = AVCaptureSession()
    private var isConfigured = false

    override init() {
        super.init()
    }

    func startScanning() {
        guard !isConfigured else {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.startRunning()
            }
            return
        }

        checkCameraPermission()
    }

    func stopScanning() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession.stopRunning()
        }
    }

    private func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor in
                    if granted {
                        self?.setupCamera()
                    } else {
                        self?.showPermissionAlert = true
                    }
                }
            }
        default:
            showPermissionAlert = true
        }
    }

    private func setupCamera() {
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }

        do {
            let videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)

            if captureSession.canAddInput(videoInput) {
                captureSession.addInput(videoInput)
            }

            let metadataOutput = AVCaptureMetadataOutput()

            if captureSession.canAddOutput(metadataOutput) {
                captureSession.addOutput(metadataOutput)

                metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                metadataOutput.metadataObjectTypes = [.qr]
            }

            isConfigured = true
            isScanning = true

            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.startRunning()
            }
        } catch {
            print("Camera setup error: \(error)")
        }
    }

    func toggleFlash() {
        guard let device = AVCaptureDevice.default(for: .video),
              device.hasTorch else { return }

        do {
            try device.lockForConfiguration()
            device.torchMode = isFlashOn ? .off : .on
            device.unlockForConfiguration()
            isFlashOn.toggle()
        } catch {
            print("Flash toggle error: \(error)")
        }
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate
extension InviteCodeScannerViewModel: AVCaptureMetadataOutputObjectsDelegate {
    nonisolated func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard let metadataObject = metadataObjects.first,
              let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject,
              let stringValue = readableObject.stringValue else { return }

        // Stop scanning after first detection
        captureSession.stopRunning()

        Task { @MainActor in
            self.scannedCode = stringValue
            self.isScanning = false
        }
    }
}

#Preview {
    InviteCodeScannerView { code in
        print("Scanned: \(code)")
    }
}
