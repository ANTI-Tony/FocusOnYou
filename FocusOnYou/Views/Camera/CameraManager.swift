//
//  CameraManager.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import AVFoundation
import SwiftUI
import Combine

// MARK: - Camera Position
enum CameraPosition {
    case front
    case back

    var avPosition: AVCaptureDevice.Position {
        switch self {
        case .front: return .front
        case .back: return .back
        }
    }
}

// MARK: - Camera Manager
class CameraManager: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var isSessionRunning = false
    @Published var currentPosition: CameraPosition = .back
    @Published var zoomFactor: CGFloat = 1.0
    @Published var exposureValue: Float = 0.0
    @Published var focusPoint: CGPoint?
    @Published var isFlashOn = false
    @Published var capturedImage: UIImage?
    @Published var error: CameraError?

    // MARK: - Session
    let session = AVCaptureSession()
    private var deviceInput: AVCaptureDeviceInput?
    private let photoOutput = AVCapturePhotoOutput()

    // MARK: - Queue
    private let sessionQueue = DispatchQueue(label: "com.focusonyou.camera.session")

    // MARK: - Zoom
    private var maxZoomFactor: CGFloat = 10.0
    private var minZoomFactor: CGFloat = 1.0

    // MARK: - Error Types
    enum CameraError: Error, LocalizedError {
        case cameraUnavailable
        case cannotAddInput
        case cannotAddOutput
        case permissionDenied

        var errorDescription: String? {
            switch self {
            case .cameraUnavailable:
                return "相机不可用"
            case .cannotAddInput:
                return "无法添加相机输入"
            case .cannotAddOutput:
                return "无法添加相机输出"
            case .permissionDenied:
                return "相机权限被拒绝"
            }
        }
    }

    // MARK: - Initialization
    override init() {
        super.init()
        checkPermissions()
    }

    // MARK: - Permissions
    func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    self?.setupSession()
                } else {
                    DispatchQueue.main.async {
                        self?.error = .permissionDenied
                    }
                }
            }
        default:
            error = .permissionDenied
        }
    }

    // MARK: - Session Setup
    private func setupSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }

            self.session.beginConfiguration()
            self.session.sessionPreset = .photo

            // Add video input
            do {
                guard let device = self.videoDevice(for: self.currentPosition) else {
                    DispatchQueue.main.async {
                        self.error = .cameraUnavailable
                    }
                    return
                }

                let input = try AVCaptureDeviceInput(device: device)

                if self.session.canAddInput(input) {
                    self.session.addInput(input)
                    self.deviceInput = input
                    self.updateZoomLimits(for: device)
                } else {
                    DispatchQueue.main.async {
                        self.error = .cannotAddInput
                    }
                    return
                }
            } catch {
                DispatchQueue.main.async {
                    self.error = .cannotAddInput
                }
                return
            }

            // Add photo output
            if self.session.canAddOutput(self.photoOutput) {
                self.session.addOutput(self.photoOutput)
                self.photoOutput.isHighResolutionCaptureEnabled = true
                self.photoOutput.maxPhotoQualityPrioritization = .quality
            } else {
                DispatchQueue.main.async {
                    self.error = .cannotAddOutput
                }
                return
            }

            self.session.commitConfiguration()
            self.startSession()
        }
    }

    // MARK: - Session Control
    func startSession() {
        sessionQueue.async { [weak self] in
            guard let self = self, !self.session.isRunning else { return }
            self.session.startRunning()
            DispatchQueue.main.async {
                self.isSessionRunning = true
            }
        }
    }

    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self = self, self.session.isRunning else { return }
            self.session.stopRunning()
            DispatchQueue.main.async {
                self.isSessionRunning = false
            }
        }
    }

    // MARK: - Camera Switch
    func switchCamera() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }

            let newPosition: CameraPosition = self.currentPosition == .back ? .front : .back

            guard let newDevice = self.videoDevice(for: newPosition) else { return }

            do {
                let newInput = try AVCaptureDeviceInput(device: newDevice)

                self.session.beginConfiguration()

                if let currentInput = self.deviceInput {
                    self.session.removeInput(currentInput)
                }

                if self.session.canAddInput(newInput) {
                    self.session.addInput(newInput)
                    self.deviceInput = newInput
                    self.updateZoomLimits(for: newDevice)
                }

                self.session.commitConfiguration()

                DispatchQueue.main.async {
                    self.currentPosition = newPosition
                    self.zoomFactor = 1.0
                }
            } catch {
                print("Error switching camera: \(error)")
            }
        }
    }

    // MARK: - Capture Photo
    func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        settings.flashMode = isFlashOn ? .on : .off

        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    // MARK: - Zoom
    func setZoom(_ factor: CGFloat) {
        guard let device = deviceInput?.device else { return }

        let clampedFactor = max(minZoomFactor, min(factor, maxZoomFactor))

        do {
            try device.lockForConfiguration()
            device.videoZoomFactor = clampedFactor
            device.unlockForConfiguration()

            DispatchQueue.main.async {
                self.zoomFactor = clampedFactor
            }
        } catch {
            print("Error setting zoom: \(error)")
        }
    }

    // MARK: - Focus
    func focus(at point: CGPoint) {
        guard let device = deviceInput?.device,
              device.isFocusPointOfInterestSupported else { return }

        do {
            try device.lockForConfiguration()

            device.focusPointOfInterest = point
            device.focusMode = .autoFocus

            if device.isExposurePointOfInterestSupported {
                device.exposurePointOfInterest = point
                device.exposureMode = .autoExpose
            }

            device.unlockForConfiguration()

            DispatchQueue.main.async {
                self.focusPoint = point
            }
        } catch {
            print("Error focusing: \(error)")
        }
    }

    // MARK: - Exposure
    func setExposure(_ value: Float) {
        guard let device = deviceInput?.device else { return }

        let minBias = device.minExposureTargetBias
        let maxBias = device.maxExposureTargetBias
        let clampedValue = max(minBias, min(value, maxBias))

        do {
            try device.lockForConfiguration()
            device.setExposureTargetBias(clampedValue)
            device.unlockForConfiguration()

            DispatchQueue.main.async {
                self.exposureValue = clampedValue
            }
        } catch {
            print("Error setting exposure: \(error)")
        }
    }

    // MARK: - Flash
    func toggleFlash() {
        isFlashOn.toggle()
    }

    // MARK: - Helpers
    private func videoDevice(for position: CameraPosition) -> AVCaptureDevice? {
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera, .builtInDualCamera, .builtInTripleCamera],
            mediaType: .video,
            position: position.avPosition
        )
        return discoverySession.devices.first
    }

    private func updateZoomLimits(for device: AVCaptureDevice) {
        minZoomFactor = device.minAvailableVideoZoomFactor
        maxZoomFactor = min(device.maxAvailableVideoZoomFactor, 10.0)
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension CameraManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            print("Error capturing photo: \(error)")
            return
        }

        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else { return }

        DispatchQueue.main.async {
            self.capturedImage = image
        }
    }
}
