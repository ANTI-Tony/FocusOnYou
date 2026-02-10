//
//  APIClient.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Foundation

// MARK: - API Configuration
enum APIConfig {
    // ========================================
    // 发布前请修改以下生产环境域名
    // ========================================

    #if DEBUG
    // 开发环境 - 本地测试
    static let baseURL = "http://localhost:8080"
    static let signalingURL = "ws://localhost:8081"
    #else
    // 生产环境 - 修改为你的域名
    // 例如: https://api.yourdomain.com
    static let baseURL = "https://api.focusonyou.app"
    static let signalingURL = "wss://ws.focusonyou.app"
    #endif

    enum Endpoint {
        // Auth
        case appleLogin
        case login
        case register
        case refreshToken
        case logout

        // User
        case currentUser
        case userProfile(String)
        case updateRole
        case updateProfile

        // Binding
        case createCoupleBinding
        case acceptCoupleBinding
        case getCoupleBinding
        case dissolveCoupleBinding
        case createFamilyGroup
        case joinFamilyGroup
        case getFamilyGroups
        case leaveFamilyGroup(Int64)

        // Session
        case createSession
        case joinSession(String)
        case switchRole(Int64)
        case endSession(Int64)
        case getSession(Int64)
        case getSessionByRoomCode(String)
        case sessionHistory

        // Rank
        case addExp
        case leaderboard(String) // type: global, couple, family

        // Photos
        case uploadPhoto
        case ratePhoto(Int64)
        case sessionPhotos(Int64)
        case photoHistory

        // Poses
        case poses
        case posesByCategory(String)
        case poseCategories
        case popularPoses
        case mostUsedPoses
        case searchPoses(String)
        case poseDetail(String)
        case usePose(String)
        case favoritePoses
        case addFavoritePose(String)
        case removeFavoritePose(String)

        // Achievements
        case achievements
        case achievementsByCategory(String)
        case achievementCategories
        case updateAchievementProgress(String)

        var path: String {
            switch self {
            case .appleLogin: return "/api/auth/apple"
            case .login: return "/api/auth/login"
            case .register: return "/api/auth/register"
            case .refreshToken: return "/api/auth/refresh"
            case .logout: return "/api/auth/logout"
            case .currentUser: return "/api/users/me"
            case .userProfile(let id): return "/api/users/\(id)"
            case .updateRole: return "/api/users/role"
            case .updateProfile: return "/api/users/profile"
            case .createCoupleBinding: return "/api/binding/couple/create"
            case .acceptCoupleBinding: return "/api/binding/couple/accept"
            case .getCoupleBinding: return "/api/binding/couple"
            case .dissolveCoupleBinding: return "/api/binding/couple"
            case .createFamilyGroup: return "/api/binding/family/create"
            case .joinFamilyGroup: return "/api/binding/family/join"
            case .getFamilyGroups: return "/api/binding/family"
            case .leaveFamilyGroup(let id): return "/api/binding/family/\(id)"
            case .createSession: return "/api/session/create"
            case .joinSession(let code): return "/api/session/join/\(code)"
            case .switchRole(let id): return "/api/session/\(id)/switch-role"
            case .endSession(let id): return "/api/session/\(id)/end"
            case .getSession(let id): return "/api/session/\(id)"
            case .getSessionByRoomCode(let code): return "/api/session/room/\(code)"
            case .sessionHistory: return "/api/session/history"
            case .addExp: return "/api/rank/exp"
            case .leaderboard(let type): return "/api/rank/leaderboard/\(type)"
            case .uploadPhoto: return "/api/photos/upload"
            case .ratePhoto(let id): return "/api/photos/\(id)/rate"
            case .sessionPhotos(let id): return "/api/photos/session/\(id)"
            case .photoHistory: return "/api/photos/history"
            case .poses: return "/api/poses"
            case .posesByCategory(let category): return "/api/poses/category/\(category)"
            case .poseCategories: return "/api/poses/categories"
            case .popularPoses: return "/api/poses/popular"
            case .mostUsedPoses: return "/api/poses/most-used"
            case .searchPoses(let query): return "/api/poses/search?query=\(query)"
            case .poseDetail(let id): return "/api/poses/\(id)"
            case .usePose(let id): return "/api/poses/\(id)/use"
            case .favoritePoses: return "/api/poses/favorites"
            case .addFavoritePose(let id): return "/api/poses/\(id)/favorite"
            case .removeFavoritePose(let id): return "/api/poses/\(id)/favorite"
            case .achievements: return "/api/achievements"
            case .achievementsByCategory(let category): return "/api/achievements/category/\(category)"
            case .achievementCategories: return "/api/achievements/categories"
            case .updateAchievementProgress(let code): return "/api/achievements/\(code)/progress"
            }
        }
    }
}

// MARK: - API Error
enum APIError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case unauthorized
    case serverError(Int)
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "无效的请求地址"
        case .networkError(let error): return "网络错误: \(error.localizedDescription)"
        case .invalidResponse: return "无效的响应"
        case .unauthorized: return "请重新登录"
        case .serverError(let code): return "服务器错误: \(code)"
        case .decodingError: return "数据解析错误"
        }
    }
}

// MARK: - API Response
struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let message: String?
    let code: Int
}

// MARK: - API Client
actor APIClient {
    static let shared = APIClient()

    private var accessToken: String?
    private var refreshToken: String?

    private init() {
        loadTokens()
    }

    // MARK: - Token Management
    private func loadTokens() {
        accessToken = UserDefaults.standard.string(forKey: "access_token")
        refreshToken = UserDefaults.standard.string(forKey: "refresh_token")
    }

    func saveTokens(access: String, refresh: String) {
        accessToken = access
        refreshToken = refresh
        UserDefaults.standard.set(access, forKey: "access_token")
        UserDefaults.standard.set(refresh, forKey: "refresh_token")
    }

    func clearTokens() {
        accessToken = nil
        refreshToken = nil
        UserDefaults.standard.removeObject(forKey: "access_token")
        UserDefaults.standard.removeObject(forKey: "refresh_token")
    }

    // MARK: - Request
    func request<T: Codable>(
        endpoint: APIConfig.Endpoint,
        method: String = "GET",
        body: Encodable? = nil
    ) async throws -> T {
        guard let url = URL(string: APIConfig.baseURL + endpoint.path) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            switch httpResponse.statusCode {
            case 200...299:
                let apiResponse = try JSONDecoder().decode(APIResponse<T>.self, from: data)
                if let responseData = apiResponse.data {
                    return responseData
                }
                throw APIError.invalidResponse
            case 401:
                throw APIError.unauthorized
            default:
                throw APIError.serverError(httpResponse.statusCode)
            }
        } catch let error as APIError {
            throw error
        } catch let error as DecodingError {
            throw APIError.decodingError(error)
        } catch {
            throw APIError.networkError(error)
        }
    }

    // MARK: - Upload Photo
    func uploadPhoto(_ imageData: Data, sessionId: String, score: Double) async throws -> Photo {
        guard let url = URL(string: APIConfig.baseURL + "/api/photos/upload") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        if let token = accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()

        // Add image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"photo.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)

        // Add session ID
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"session_id\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(sessionId)\r\n".data(using: .utf8)!)

        // Add score
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"score\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(score)\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(APIResponse<Photo>.self, from: data)

        guard let photo = response.data else {
            throw APIError.invalidResponse
        }

        return photo
    }
}
