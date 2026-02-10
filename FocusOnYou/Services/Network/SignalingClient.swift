//
//  SignalingClient.swift
//  FocusOnYou
//
//  WebSocket signaling client for WebRTC
//

import Foundation

// MARK: - Signaling Message Types
enum SignalingMessageType: String, Codable {
    case connected
    case authenticate
    case authenticated
    case authFailed = "auth_failed"
    case joinRoom = "join_room"
    case roomJoined = "room_joined"
    case leaveRoom = "leave_room"
    case participantJoined = "participant_joined"
    case participantLeft = "participant_left"
    case shouldCreateOffer = "should_create_offer"
    case offer
    case answer
    case iceCandidate = "ice_candidate"
    case switchRole = "switch_role"
    case roleSwitched = "role_switched"
    case captureCommand = "capture_command"
    case poseGuidance = "pose_guidance"
    case focusPoint = "focus_point"
    case chatMessage = "chat_message"
    case ping
    case pong
    case error
}

// MARK: - Signaling Message
struct SignalingMessage: Codable {
    let type: String
    let payload: [String: AnyCodable]?
    let timestamp: Int64?
}

// MARK: - AnyCodable for dynamic JSON
struct AnyCodable: Codable {
    let value: Any

    init(_ value: Any) {
        self.value = value
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let intValue = try? container.decode(Int.self) {
            value = intValue
        } else if let doubleValue = try? container.decode(Double.self) {
            value = doubleValue
        } else if let stringValue = try? container.decode(String.self) {
            value = stringValue
        } else if let boolValue = try? container.decode(Bool.self) {
            value = boolValue
        } else if let arrayValue = try? container.decode([AnyCodable].self) {
            value = arrayValue.map { $0.value }
        } else if let dictValue = try? container.decode([String: AnyCodable].self) {
            value = dictValue.mapValues { $0.value }
        } else {
            value = NSNull()
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()

        switch value {
        case let intValue as Int:
            try container.encode(intValue)
        case let doubleValue as Double:
            try container.encode(doubleValue)
        case let stringValue as String:
            try container.encode(stringValue)
        case let boolValue as Bool:
            try container.encode(boolValue)
        case let arrayValue as [Any]:
            try container.encode(arrayValue.map { AnyCodable($0) })
        case let dictValue as [String: Any]:
            try container.encode(dictValue.mapValues { AnyCodable($0) })
        default:
            try container.encodeNil()
        }
    }
}

// MARK: - Signaling Events
protocol SignalingClientDelegate: AnyObject {
    func signalingClientDidConnect(_ client: SignalingClient)
    func signalingClientDidDisconnect(_ client: SignalingClient)
    func signalingClient(_ client: SignalingClient, didReceiveOffer sdp: String, from clientId: String)
    func signalingClient(_ client: SignalingClient, didReceiveAnswer sdp: String, from clientId: String)
    func signalingClient(_ client: SignalingClient, didReceiveCandidate candidate: String, from clientId: String)
    func signalingClient(_ client: SignalingClient, participantJoined clientId: String, userId: String, role: String)
    func signalingClient(_ client: SignalingClient, participantLeft clientId: String)
    func signalingClient(_ client: SignalingClient, shouldCreateOfferFor targetClientId: String)
    func signalingClient(_ client: SignalingClient, didReceiveCaptureCommand command: String)
    func signalingClient(_ client: SignalingClient, didReceivePoseGuidance poseId: String, instruction: String?)
    func signalingClient(_ client: SignalingClient, didReceiveFocusPoint x: Double, y: Double, action: String)
    func signalingClient(_ client: SignalingClient, didReceiveChatMessage message: String, from userId: String)
    func signalingClient(_ client: SignalingClient, roleSwitched clientId: String, newRole: String)
    func signalingClient(_ client: SignalingClient, didReceiveError message: String)
}

// MARK: - Signaling Client
class SignalingClient: NSObject {
    weak var delegate: SignalingClientDelegate?

    private var webSocket: URLSessionWebSocketTask?
    private var urlSession: URLSession!
    private var isConnected = false
    private var clientId: String?
    private var iceServers: [[String: Any]] = []

    private var pingTimer: Timer?
    private var reconnectAttempts = 0
    private let maxReconnectAttempts = 5

    override init() {
        super.init()
        urlSession = URLSession(configuration: .default, delegate: self, delegateQueue: .main)
    }

    // MARK: - Connection
    func connect(withToken token: String) {
        guard let url = URL(string: APIConfig.signalingURL) else {
            print("Invalid signaling URL")
            return
        }

        webSocket = urlSession.webSocketTask(with: url)
        webSocket?.resume()

        // Store token for authentication after connection
        UserDefaults.standard.set(token, forKey: "signaling_token")

        receiveMessage()
    }

    func disconnect() {
        stopPingTimer()
        webSocket?.cancel(with: .normalClosure, reason: nil)
        webSocket = nil
        isConnected = false
        clientId = nil
    }

    // MARK: - Room Operations
    func joinRoom(roomCode: String, role: String, sessionId: Int64) {
        let payload: [String: Any] = [
            "roomCode": roomCode,
            "role": role,
            "sessionId": sessionId
        ]
        sendMessage(type: "join_room", payload: payload)
    }

    func leaveRoom() {
        sendMessage(type: "leave_room", payload: nil)
    }

    // MARK: - WebRTC Signaling
    func sendOffer(sdp: String, to targetClientId: String) {
        let payload: [String: Any] = [
            "targetClientId": targetClientId,
            "sdp": sdp
        ]
        sendMessage(type: "offer", payload: payload)
    }

    func sendAnswer(sdp: String, to targetClientId: String) {
        let payload: [String: Any] = [
            "targetClientId": targetClientId,
            "sdp": sdp
        ]
        sendMessage(type: "answer", payload: payload)
    }

    func sendIceCandidate(_ candidate: String, to targetClientId: String) {
        let payload: [String: Any] = [
            "targetClientId": targetClientId,
            "candidate": candidate
        ]
        sendMessage(type: "ice_candidate", payload: payload)
    }

    // MARK: - Session Commands
    func switchRole(to newRole: String) {
        let payload: [String: Any] = ["newRole": newRole]
        sendMessage(type: "switch_role", payload: payload)
    }

    func sendCaptureCommand(_ command: String) {
        let payload: [String: Any] = ["command": command]
        sendMessage(type: "capture_command", payload: payload)
    }

    func sendPoseGuidance(poseId: String, instruction: String?, imageUrl: String?) {
        var payload: [String: Any] = ["poseId": poseId]
        if let instruction = instruction {
            payload["instruction"] = instruction
        }
        if let imageUrl = imageUrl {
            payload["imageUrl"] = imageUrl
        }
        sendMessage(type: "pose_guidance", payload: payload)
    }

    func sendFocusPoint(x: Double, y: Double, action: String) {
        let payload: [String: Any] = [
            "x": x,
            "y": y,
            "action": action
        ]
        sendMessage(type: "focus_point", payload: payload)
    }

    func sendChatMessage(_ message: String) {
        let payload: [String: Any] = ["message": message]
        sendMessage(type: "chat_message", payload: payload)
    }

    // MARK: - Private Methods
    private func authenticate() {
        guard let token = UserDefaults.standard.string(forKey: "signaling_token") else {
            print("No token available for authentication")
            return
        }

        let payload: [String: Any] = ["token": token]
        sendMessage(type: "authenticate", payload: payload)
    }

    private func sendMessage(type: String, payload: [String: Any]?) {
        var message: [String: Any] = ["type": type]
        if let payload = payload {
            message["payload"] = payload
        }

        guard let data = try? JSONSerialization.data(withJSONObject: message),
              let jsonString = String(data: data, encoding: .utf8) else {
            return
        }

        webSocket?.send(.string(jsonString)) { error in
            if let error = error {
                print("Failed to send message: \(error)")
            }
        }
    }

    private func receiveMessage() {
        webSocket?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self?.handleMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self?.handleMessage(text)
                    }
                @unknown default:
                    break
                }
                self?.receiveMessage()

            case .failure(let error):
                print("WebSocket receive error: \(error)")
                self?.handleDisconnect()
            }
        }
    }

    private func handleMessage(_ text: String) {
        guard let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = json["type"] as? String else {
            return
        }

        let payload = json["payload"] as? [String: Any]

        switch type {
        case "connected":
            clientId = payload?["clientId"] as? String
            if let servers = payload?["iceServers"] as? [[String: Any]] {
                iceServers = servers
            }
            authenticate()

        case "authenticated":
            isConnected = true
            reconnectAttempts = 0
            startPingTimer()
            delegate?.signalingClientDidConnect(self)

        case "auth_failed":
            let message = payload?["message"] as? String ?? "Authentication failed"
            delegate?.signalingClient(self, didReceiveError: message)
            disconnect()

        case "room_joined":
            // Room joined successfully
            break

        case "participant_joined":
            if let clientId = payload?["clientId"] as? String,
               let userId = payload?["userId"] as? String,
               let role = payload?["role"] as? String {
                delegate?.signalingClient(self, participantJoined: clientId, userId: userId, role: role)
            }

        case "participant_left":
            if let clientId = payload?["clientId"] as? String {
                delegate?.signalingClient(self, participantLeft: clientId)
            }

        case "should_create_offer":
            if let targetClientId = payload?["targetClientId"] as? String {
                delegate?.signalingClient(self, shouldCreateOfferFor: targetClientId)
            }

        case "offer":
            if let sdp = payload?["sdp"] as? String,
               let fromClientId = payload?["fromClientId"] as? String {
                delegate?.signalingClient(self, didReceiveOffer: sdp, from: fromClientId)
            }

        case "answer":
            if let sdp = payload?["sdp"] as? String,
               let fromClientId = payload?["fromClientId"] as? String {
                delegate?.signalingClient(self, didReceiveAnswer: sdp, from: fromClientId)
            }

        case "ice_candidate":
            if let candidate = payload?["candidate"] as? String,
               let fromClientId = payload?["fromClientId"] as? String {
                delegate?.signalingClient(self, didReceiveCandidate: candidate, from: fromClientId)
            }

        case "role_switched":
            if let clientId = payload?["clientId"] as? String,
               let newRole = payload?["newRole"] as? String {
                delegate?.signalingClient(self, roleSwitched: clientId, newRole: newRole)
            }

        case "capture_command":
            if let command = payload?["command"] as? String {
                delegate?.signalingClient(self, didReceiveCaptureCommand: command)
            }

        case "pose_guidance":
            if let poseId = payload?["poseId"] as? String {
                let instruction = payload?["instruction"] as? String
                delegate?.signalingClient(self, didReceivePoseGuidance: poseId, instruction: instruction)
            }

        case "focus_point":
            if let x = payload?["x"] as? Double,
               let y = payload?["y"] as? Double,
               let action = payload?["action"] as? String {
                delegate?.signalingClient(self, didReceiveFocusPoint: x, y: y, action: action)
            }

        case "chat_message":
            if let message = payload?["message"] as? String,
               let fromUserId = payload?["fromUserId"] as? String {
                delegate?.signalingClient(self, didReceiveChatMessage: message, from: fromUserId)
            }

        case "pong":
            // Received pong, connection is alive
            break

        case "error":
            let message = payload?["message"] as? String ?? "Unknown error"
            delegate?.signalingClient(self, didReceiveError: message)

        default:
            print("Unknown message type: \(type)")
        }
    }

    private func handleDisconnect() {
        isConnected = false
        stopPingTimer()
        delegate?.signalingClientDidDisconnect(self)

        // Attempt to reconnect
        if reconnectAttempts < maxReconnectAttempts {
            reconnectAttempts += 1
            let delay = Double(reconnectAttempts) * 2.0 // Exponential backoff
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                if let token = UserDefaults.standard.string(forKey: "signaling_token") {
                    self?.connect(withToken: token)
                }
            }
        }
    }

    private func startPingTimer() {
        pingTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.sendMessage(type: "ping", payload: nil)
        }
    }

    private func stopPingTimer() {
        pingTimer?.invalidate()
        pingTimer = nil
    }

    // MARK: - Public Accessors
    var currentClientId: String? {
        return clientId
    }

    var currentIceServers: [[String: Any]] {
        return iceServers
    }
}

// MARK: - URLSessionWebSocketDelegate
extension SignalingClient: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        print("WebSocket connected")
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        print("WebSocket closed with code: \(closeCode)")
        handleDisconnect()
    }
}
