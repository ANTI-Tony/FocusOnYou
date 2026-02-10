//
//  QRScannerView.swift
//  FocusOnYou
//
//  QR Code scanner for joining sessions
//

import SwiftUI
import AVFoundation
import Combine

struct QRScannerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @StateObject private var scannerVM = QRScannerViewModel()
    @State private var showManualEntry = false
    @State private var manualCode = ""
    @State private var isProcessing = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Camera Preview
                QRCameraPreview(session: scannerVM.captureSession)
                    .ignoresSafeArea()

                // Overlay
                VStack {
                    Spacer()

                    // Scanner Frame
                    ZStack {
                        // Corners
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.appAccent, lineWidth: 4)
                            .frame(width: 250, height: 250)

                        // Scanning line animation
                        if scannerVM.isScanning {
                            ScanningLine()
                        }
                    }

                    Spacer()

                    // Instructions
                    VStack(spacing: 16) {
                        Text("将二维码放入框内扫描")
                            .font(.appSubheadline)
                            .foregroundColor(.white)

                        // Manual entry button
                        Button(action: { showManualEntry = true }) {
                            HStack {
                                Image(systemName: "keyboard")
                                Text("手动输入房间码")
                            }
                            .font(.appCaption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(20)
                        }
                    }
                    .padding(.bottom, 60)
                }

                // Processing overlay
                if isProcessing {
                    Color.black.opacity(0.6)
                        .ignoresSafeArea()

                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.white)

                        Text("加入房间中...")
                            .font(.appSubheadline)
                            .foregroundColor(.white)
                    }
                }
            }
            .navigationTitle("扫码加入")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { scannerVM.toggleFlash() }) {
                        Image(systemName: scannerVM.isFlashOn ? "bolt.fill" : "bolt.slash")
                            .foregroundColor(scannerVM.isFlashOn ? .appWarning : .white)
                    }
                }
            }
            .onAppear {
                scannerVM.startScanning()
            }
            .onDisappear {
                scannerVM.stopScanning()
            }
            .onChange(of: scannerVM.scannedCode) { _, code in
                if let code = code {
                    joinSession(code: code)
                }
            }
            .sheet(isPresented: $showManualEntry) {
                ManualCodeEntrySheet(code: $manualCode) { code in
                    joinSession(code: code)
                }
            }
            .alert("加入失败", isPresented: $scannerVM.showError) {
                Button("重试", role: .cancel) {
                    scannerVM.scannedCode = nil
                    scannerVM.startScanning()
                }
            } message: {
                Text(scannerVM.errorMessage ?? "请检查房间码是否正确")
            }
            .alert("相机权限", isPresented: $scannerVM.showPermissionAlert) {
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
    }

    private func joinSession(code: String) {
        isProcessing = true
        scannerVM.stopScanning()

        // Simulate joining
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isProcessing = false
            // Success - dismiss and start session
            dismiss()
        }
    }
}

// MARK: - QR Scanner ViewModel
@MainActor
class QRScannerViewModel: NSObject, ObservableObject {
    @Published var scannedCode: String?
    @Published var isScanning = false
    @Published var isFlashOn = false
    @Published var showError = false
    @Published var errorMessage: String?
    @Published var showPermissionAlert = false

    let captureSession = AVCaptureSession()
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    private var isConfigured = false

    override init() {
        super.init()
    }

    func startScanning() {
        guard !isConfigured else {
            if !captureSession.isRunning {
                DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                    self?.captureSession.startRunning()
                }
            }
            isScanning = true
            return
        }

        checkCameraPermission()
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
        case .denied, .restricted:
            showPermissionAlert = true
        @unknown default:
            showPermissionAlert = true
        }
    }

    private func setupCamera() {
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            errorMessage = "无法访问相机"
            showError = true
            return
        }

        let videoInput: AVCaptureDeviceInput
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            errorMessage = "相机初始化失败"
            showError = true
            return
        }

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
    }

    func stopScanning() {
        if captureSession.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.stopRunning()
            }
        }
        isScanning = false
    }

    func toggleFlash() {
        guard let device = AVCaptureDevice.default(for: .video),
              device.hasTorch else { return }

        do {
            try device.lockForConfiguration()
            device.torchMode = isFlashOn ? .off : .on
            isFlashOn.toggle()
            device.unlockForConfiguration()
        } catch {
            // Handle error
        }
    }
}

extension QRScannerViewModel: AVCaptureMetadataOutputObjectsDelegate {
    nonisolated func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let stringValue = metadataObject.stringValue else { return }

        // Vibrate
        AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))

        Task { @MainActor in
            self.scannedCode = stringValue
            self.stopScanning()
        }
    }
}

// MARK: - QR Camera Preview
struct QRCameraPreview: UIViewRepresentable {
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

// MARK: - Scanning Line
struct ScanningLine: View {
    @State private var offset: CGFloat = -100

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [.clear, .appAccent, .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: 230, height: 2)
            .offset(y: offset)
            .onAppear {
                withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: true)) {
                    offset = 100
                }
            }
    }
}

// MARK: - Manual Code Entry Sheet
struct ManualCodeEntrySheet: View {
    @Binding var code: String
    @Environment(\.dismiss) var dismiss
    let onSubmit: (String) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                VStack(spacing: 24) {
                    // Code Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("房间码")
                            .font(.appCaption)
                            .foregroundColor(.appTextSecondary)

                        TextField("输入6位房间码", text: $code)
                            .font(.system(size: 32, weight: .bold, design: .monospaced))
                            .foregroundColor(.appTextPrimary)
                            .multilineTextAlignment(.center)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color.appCard)
                            .cornerRadius(12)
                            .onChange(of: code) { _, newValue in
                                // Limit to 6 characters
                                if newValue.count > 6 {
                                    code = String(newValue.prefix(6))
                                }
                            }
                    }
                    .padding(.horizontal, 20)

                    // Join Button
                    Button(action: {
                        onSubmit(code)
                        dismiss()
                    }) {
                        Text("加入房间")
                            .font(.appHeadline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(code.count == 6 ? Color.appAccent : Color.appTextTertiary)
                            .cornerRadius(16)
                    }
                    .disabled(code.count != 6)
                    .padding(.horizontal, 20)

                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationTitle("手动输入")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
        }
        .presentationDetents([.height(300)])
    }
}

#Preview {
    QRScannerView()
        .environmentObject(AppState())
}
