//
//  WebRTCManager.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//
//  注意：需要添加 GoogleWebRTC 依赖
//  在 Package.swift 或通过 SPM 添加:
//  .package(url: "https://github.com/nicksotira/WebRTC.git", from: "1.1.0")
//

import Foundation
import AVFoundation
import Combine

// MARK: - WebRTC Configuration
/*
 WebRTC 配置说明：

 1. STUN/TURN 服务器配置
    - STUN: 用于 NAT 穿透，获取公网 IP
    - TURN: 当 P2P 无法直连时的中继服务器

 2. 推荐的免费 STUN 服务器：
    - stun:stun.l.google.com:19302
    - stun:stun1.l.google.com:19302

 3. TURN 服务器需要自建或使用付费服务：
    - Twilio: https://www.twilio.com/stun-turn
    - Xirsys: https://xirsys.com/

 4. 延迟优化参数：
    - 视频编码: H.264 (硬件加速)
    - 分辨率: 720p (1280x720) 平衡质量和延迟
    - 帧率: 30fps
    - 比特率: 1.5-2.5 Mbps
*/

struct RTCConfig {
    static let iceServers = [
        "stun:stun.l.google.com:19302",
        "stun:stun1.l.google.com:19302"
    ]

    // TURN 服务器（需要自建）
    static let turnServer = "turn:turn.focusonyou.app:3478"
    static let turnUsername = "focusonyou"
    static let turnPassword = "your-turn-password"

    // 视频参数
    static let videoWidth = 1280
    static let videoHeight = 720
    static let videoFPS = 30
    static let videoBitrate = 2_000_000  // 2 Mbps

    // 音频参数
    static let audioBitrate = 64_000  // 64 kbps
}

// MARK: - WebRTC State
enum RTCConnectionState {
    case disconnected
    case connecting
    case connected
    case failed
}

// MARK: - WebRTC Manager Protocol
protocol WebRTCManagerDelegate: AnyObject {
    func webRTCManager(_ manager: WebRTCManagerProtocol, didChangeState state: RTCConnectionState)
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveRemoteVideoTrack track: Any)
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveAnnotation data: Data)
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveRoleSwitchRequest fromUserId: String)
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveCaptureCommand command: String)
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceivePoseGuidance poseId: String, instruction: String?)
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveFocusPoint x: Double, y: Double, action: String)
}

// Default implementation for optional methods
extension WebRTCManagerDelegate {
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveRemoteVideoTrack track: Any) {}
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveAnnotation data: Data) {}
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveRoleSwitchRequest fromUserId: String) {}
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveCaptureCommand command: String) {}
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceivePoseGuidance poseId: String, instruction: String?) {}
    func webRTCManager(_ manager: WebRTCManagerProtocol, didReceiveFocusPoint x: Double, y: Double, action: String) {}
}

protocol WebRTCManagerProtocol {
    var delegate: WebRTCManagerDelegate? { get set }
    var connectionState: RTCConnectionState { get }

    func connect(roomCode: String, role: String, sessionId: Int64, token: String)
    func disconnect()
    func sendCaptureCommand(_ command: String)
    func sendPoseGuidance(poseId: String, instruction: String?, imageUrl: String?)
    func sendFocusPoint(x: Double, y: Double, action: String)
    func switchRole(to newRole: String)
}

// MARK: - WebRTC Manager Implementation
/// 实际的 WebRTC 实现需要导入 GoogleWebRTC SDK
/// 这里提供接口定义和模拟实现用于开发
class WebRTCManager: NSObject, WebRTCManagerProtocol, ObservableObject {
    weak var delegate: WebRTCManagerDelegate?

    @Published private(set) var connectionState: RTCConnectionState = .disconnected
    @Published var latency: Int = 0  // 毫秒

    private var signalingClient: SignalingClient?
    private var roomCode: String?
    private var currentRole: String?
    private var sessionId: Int64?
    private var remoteClientId: String?

    // MARK: - Connection
    func connect(roomCode: String, role: String, sessionId: Int64, token: String) {
        self.roomCode = roomCode
        self.currentRole = role
        self.sessionId = sessionId
        connectionState = .connecting

        // 创建并连接信令客户端
        signalingClient = SignalingClient()
        signalingClient?.delegate = self
        signalingClient?.connect(withToken: token)
    }

    func disconnect() {
        signalingClient?.leaveRoom()
        signalingClient?.disconnect()
        signalingClient = nil
        connectionState = .disconnected
        remoteClientId = nil
    }

    // MARK: - Commands (Photographer -> Model)
    func sendCaptureCommand(_ command: String) {
        signalingClient?.sendCaptureCommand(command)
    }

    func sendPoseGuidance(poseId: String, instruction: String?, imageUrl: String?) {
        signalingClient?.sendPoseGuidance(poseId: poseId, instruction: instruction, imageUrl: imageUrl)
    }

    func sendFocusPoint(x: Double, y: Double, action: String) {
        signalingClient?.sendFocusPoint(x: x, y: y, action: action)
    }

    func switchRole(to newRole: String) {
        currentRole = newRole
        signalingClient?.switchRole(to: newRole)
    }

    // MARK: - WebRTC Signaling (实际实现需要 GoogleWebRTC SDK)
    private func createOffer(for targetClientId: String) {
        // 实际实现：
        // 1. 创建 RTCPeerConnection
        // 2. 添加本地媒体轨道
        // 3. 创建 offer SDP
        // 4. 设置本地描述
        // 5. 通过信令发送 offer

        self.remoteClientId = targetClientId

        // 模拟发送 offer
        let mockSDP = "v=0\r\no=- 123456 2 IN IP4 127.0.0.1\r\n..."
        signalingClient?.sendOffer(sdp: mockSDP, to: targetClientId)
    }

    private func handleOffer(sdp: String, from clientId: String) {
        // 实际实现：
        // 1. 设置远程描述
        // 2. 创建 answer SDP
        // 3. 设置本地描述
        // 4. 通过信令发送 answer

        self.remoteClientId = clientId

        // 模拟发送 answer
        let mockAnswer = "v=0\r\no=- 654321 2 IN IP4 127.0.0.1\r\n..."
        signalingClient?.sendAnswer(sdp: mockAnswer, to: clientId)
    }

    private func handleAnswer(sdp: String, from clientId: String) {
        // 实际实现：设置远程描述
        print("Received answer from \(clientId)")

        // 连接建立
        DispatchQueue.main.async {
            self.connectionState = .connected
            self.delegate?.webRTCManager(self, didChangeState: .connected)
        }
    }

    private func handleIceCandidate(candidate: String, from clientId: String) {
        // 实际实现：添加 ICE candidate 到 peer connection
        print("Received ICE candidate from \(clientId)")
    }
}

// MARK: - SignalingClientDelegate
extension WebRTCManager: SignalingClientDelegate {
    func signalingClientDidConnect(_ client: SignalingClient) {
        // 信令连接成功后加入房间
        guard let roomCode = roomCode, let role = currentRole, let sessionId = sessionId else { return }
        client.joinRoom(roomCode: roomCode, role: role, sessionId: sessionId)
    }

    func signalingClientDidDisconnect(_ client: SignalingClient) {
        DispatchQueue.main.async {
            self.connectionState = .disconnected
            self.delegate?.webRTCManager(self, didChangeState: .disconnected)
        }
    }

    func signalingClient(_ client: SignalingClient, didReceiveOffer sdp: String, from clientId: String) {
        handleOffer(sdp: sdp, from: clientId)
    }

    func signalingClient(_ client: SignalingClient, didReceiveAnswer sdp: String, from clientId: String) {
        handleAnswer(sdp: sdp, from: clientId)
    }

    func signalingClient(_ client: SignalingClient, didReceiveCandidate candidate: String, from clientId: String) {
        handleIceCandidate(candidate: candidate, from: clientId)
    }

    func signalingClient(_ client: SignalingClient, participantJoined clientId: String, userId: String, role: String) {
        print("Participant joined: \(userId) as \(role)")
    }

    func signalingClient(_ client: SignalingClient, participantLeft clientId: String) {
        if clientId == remoteClientId {
            remoteClientId = nil
            DispatchQueue.main.async {
                self.connectionState = .disconnected
                self.delegate?.webRTCManager(self, didChangeState: .disconnected)
            }
        }
    }

    func signalingClient(_ client: SignalingClient, shouldCreateOfferFor targetClientId: String) {
        createOffer(for: targetClientId)
    }

    func signalingClient(_ client: SignalingClient, didReceiveCaptureCommand command: String) {
        DispatchQueue.main.async {
            self.delegate?.webRTCManager(self, didReceiveCaptureCommand: command)
        }
    }

    func signalingClient(_ client: SignalingClient, didReceivePoseGuidance poseId: String, instruction: String?) {
        DispatchQueue.main.async {
            self.delegate?.webRTCManager(self, didReceivePoseGuidance: poseId, instruction: instruction)
        }
    }

    func signalingClient(_ client: SignalingClient, didReceiveFocusPoint x: Double, y: Double, action: String) {
        DispatchQueue.main.async {
            self.delegate?.webRTCManager(self, didReceiveFocusPoint: x, y: y, action: action)
        }
    }

    func signalingClient(_ client: SignalingClient, didReceiveChatMessage message: String, from userId: String) {
        print("Chat message from \(userId): \(message)")
    }

    func signalingClient(_ client: SignalingClient, roleSwitched clientId: String, newRole: String) {
        print("Role switched: \(clientId) -> \(newRole)")
    }

    func signalingClient(_ client: SignalingClient, didReceiveError message: String) {
        print("Signaling error: \(message)")
        DispatchQueue.main.async {
            self.connectionState = .failed
            self.delegate?.webRTCManager(self, didChangeState: .failed)
        }
    }
}
