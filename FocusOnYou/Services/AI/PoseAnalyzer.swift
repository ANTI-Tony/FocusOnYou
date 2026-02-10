//
//  PoseAnalyzer.swift
//  FocusOnYou
//
//  Created by FocusOnYou Team on 2026/2/10.
//

import Vision
import CoreImage
import UIKit

// MARK: - Analysis Result
struct PhotoAnalysisResult {
    var poseScore: Double = 0
    var lightScore: Double = 0
    var compositionScore: Double = 0
    var faceScore: Double = 0
    var totalScore: Double = 0
    var feedback: [String] = []
    var expEarned: Int = 0

    var isGoodShot: Bool {
        totalScore >= 75
    }

    mutating func calculateTotal() {
        // 加权计算: 姿势30% + 光线20% + 构图25% + 人脸25%
        totalScore = poseScore * 0.30 + lightScore * 0.20 + compositionScore * 0.25 + faceScore * 0.25

        // 根据总分计算经验值
        if totalScore >= 90 {
            expEarned = 50 + 20  // 基础 + 高分奖励
        } else if totalScore >= 75 {
            expEarned = 35
        } else if totalScore >= 60 {
            expEarned = 20
        } else {
            expEarned = 10
        }
    }
}

// MARK: - Pose Analyzer
class PoseAnalyzer {
    static let shared = PoseAnalyzer()

    // Vision requests
    private lazy var poseRequest: VNDetectHumanBodyPoseRequest = {
        let request = VNDetectHumanBodyPoseRequest()
        return request
    }()

    private lazy var faceRequest: VNDetectFaceLandmarksRequest = {
        let request = VNDetectFaceLandmarksRequest()
        return request
    }()

    private lazy var faceRectRequest: VNDetectFaceRectanglesRequest = {
        let request = VNDetectFaceRectanglesRequest()
        return request
    }()

    private init() {}

    // MARK: - Full Analysis
    func analyzeImage(_ image: UIImage) async -> PhotoAnalysisResult {
        guard let cgImage = image.cgImage else {
            return PhotoAnalysisResult()
        }

        var result = PhotoAnalysisResult()

        // 并行执行各项分析
        async let poseAnalysis = analyzePose(cgImage)
        async let faceAnalysis = analyzeFace(cgImage)
        async let lightAnalysis = analyzeLight(cgImage)
        async let compositionAnalysis = analyzeComposition(cgImage)

        result.poseScore = await poseAnalysis
        result.faceScore = await faceAnalysis
        result.lightScore = await lightAnalysis
        result.compositionScore = await compositionAnalysis

        result.calculateTotal()
        result.feedback = generateFeedback(result)

        return result
    }

    // MARK: - Pose Analysis (姿势检测)
    private func analyzePose(_ cgImage: CGImage) async -> Double {
        return await withCheckedContinuation { continuation in
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

            do {
                try handler.perform([poseRequest])

                guard let observation = poseRequest.results?.first else {
                    continuation.resume(returning: 60.0) // 未检测到人体
                    return
                }

                // 获取关键点
                let points = try? observation.recognizedPoints(.all)

                guard let points = points, !points.isEmpty else {
                    continuation.resume(returning: 60.0)
                    return
                }

                // 计算姿势稳定性和对称性
                var score = 70.0

                // 检查关键点置信度
                let highConfidenceCount = points.values.filter { $0.confidence > 0.5 }.count
                let confidenceRatio = Double(highConfidenceCount) / Double(points.count)
                score += confidenceRatio * 20

                // 检查身体是否在画面中央
                if let nose = points[.nose], nose.confidence > 0.5 {
                    let centerOffset = abs(nose.location.x - 0.5)
                    if centerOffset < 0.2 {
                        score += 10
                    }
                }

                continuation.resume(returning: min(100, score))
            } catch {
                continuation.resume(returning: 50.0)
            }
        }
    }

    // MARK: - Face Analysis (人脸检测)
    private func analyzeFace(_ cgImage: CGImage) async -> Double {
        return await withCheckedContinuation { continuation in
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

            do {
                try handler.perform([faceRequest])

                guard let observation = faceRequest.results?.first else {
                    continuation.resume(returning: 70.0) // 未检测到人脸（可能是背影等）
                    return
                }

                var score = 70.0

                // 检查人脸是否被遮挡
                if let landmarks = observation.landmarks {
                    // 左眼和右眼都检测到
                    if landmarks.leftEye != nil && landmarks.rightEye != nil {
                        score += 10
                    }

                    // 检测闭眼 (Eye Aspect Ratio)
                    if let leftEye = landmarks.leftEye, let rightEye = landmarks.rightEye {
                        let leftEAR = calculateEAR(leftEye)
                        let rightEAR = calculateEAR(rightEye)
                        let avgEAR = (leftEAR + rightEAR) / 2

                        if avgEAR > 0.2 { // 眼睛睁开
                            score += 15
                        } else {
                            score -= 10 // 闭眼扣分
                        }
                    }

                    // 嘴巴检测到
                    if landmarks.outerLips != nil {
                        score += 5
                    }
                }

                continuation.resume(returning: min(100, max(0, score)))
            } catch {
                continuation.resume(returning: 50.0)
            }
        }
    }

    // MARK: - Light Analysis (光线评估)
    private func analyzeLight(_ cgImage: CGImage) async -> Double {
        return await withCheckedContinuation { continuation in
            let ciImage = CIImage(cgImage: cgImage)

            // 计算平均亮度
            let extent = ciImage.extent
            let filter = CIFilter(name: "CIAreaAverage", parameters: [
                kCIInputImageKey: ciImage,
                kCIInputExtentKey: CIVector(cgRect: extent)
            ])

            guard let outputImage = filter?.outputImage else {
                continuation.resume(returning: 70.0)
                return
            }

            var bitmap = [UInt8](repeating: 0, count: 4)
            let context = CIContext()
            context.render(outputImage, toBitmap: &bitmap, rowBytes: 4, bounds: CGRect(x: 0, y: 0, width: 1, height: 1), format: .RGBA8, colorSpace: nil)

            let r = Double(bitmap[0]) / 255.0
            let g = Double(bitmap[1]) / 255.0
            let b = Double(bitmap[2]) / 255.0

            // 计算亮度 (ITU-R BT.709)
            let brightness = 0.2126 * r + 0.7152 * g + 0.0722 * b

            var score = 70.0

            // 理想亮度在 0.3-0.7 之间
            if brightness >= 0.3 && brightness <= 0.7 {
                score = 90.0 + (1 - abs(brightness - 0.5) * 2) * 10
            } else if brightness < 0.2 {
                score = 50.0 + brightness * 100 // 太暗
            } else if brightness > 0.8 {
                score = 50.0 + (1 - brightness) * 100 // 太亮
            } else {
                score = 70.0
            }

            continuation.resume(returning: min(100, max(0, score)))
        }
    }

    // MARK: - Composition Analysis (构图分析)
    private func analyzeComposition(_ cgImage: CGImage) async -> Double {
        return await withCheckedContinuation { continuation in
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

            do {
                try handler.perform([faceRectRequest])

                var score = 70.0

                if let face = faceRectRequest.results?.first {
                    let faceCenter = CGPoint(
                        x: face.boundingBox.midX,
                        y: face.boundingBox.midY
                    )

                    // 三分法评估
                    let thirdPoints: [CGPoint] = [
                        CGPoint(x: 1.0/3.0, y: 1.0/3.0),
                        CGPoint(x: 2.0/3.0, y: 1.0/3.0),
                        CGPoint(x: 1.0/3.0, y: 2.0/3.0),
                        CGPoint(x: 2.0/3.0, y: 2.0/3.0)
                    ]

                    // 找到最近的三分点
                    var minDistance = Double.infinity
                    for point in thirdPoints {
                        let distance = hypot(faceCenter.x - point.x, faceCenter.y - point.y)
                        minDistance = min(minDistance, distance)
                    }

                    // 距离三分点越近，分数越高
                    if minDistance < 0.1 {
                        score = 95.0
                    } else if minDistance < 0.2 {
                        score = 85.0
                    } else if minDistance < 0.3 {
                        score = 75.0
                    }

                    // 头部空间检查 (头顶应留有空间)
                    let topSpace = 1.0 - (face.boundingBox.maxY)
                    if topSpace > 0.1 && topSpace < 0.3 {
                        score += 5
                    }
                }

                continuation.resume(returning: min(100, score))
            } catch {
                continuation.resume(returning: 70.0)
            }
        }
    }

    // MARK: - Helpers
    private func calculateEAR(_ eye: VNFaceLandmarkRegion2D) -> Double {
        // Eye Aspect Ratio 简化计算
        guard eye.pointCount >= 6 else { return 0.3 }

        let points = eye.normalizedPoints
        // 简化的 EAR 计算
        let height = abs(points[1].y - points[5].y) + abs(points[2].y - points[4].y)
        let width = abs(points[0].x - points[3].x)

        return width > 0 ? Double(height / (2 * width)) : 0.3
    }

    private func generateFeedback(_ result: PhotoAnalysisResult) -> [String] {
        var feedback: [String] = []

        if result.poseScore < 70 {
            feedback.append("姿势可以更自然一些")
        }
        if result.lightScore < 70 {
            feedback.append("光线不够理想，试试靠近窗户")
        }
        if result.compositionScore < 70 {
            feedback.append("尝试将人物放在三分线上")
        }
        if result.faceScore < 70 {
            feedback.append("注意面部表情和眼神")
        }

        if feedback.isEmpty && result.totalScore >= 85 {
            feedback.append("拍得很棒！")
        }

        return feedback
    }
}

// MARK: - Pose Matching (姿势匹配)
extension PoseAnalyzer {
    /// 将当前姿势与参考姿势进行匹配
    func matchPose(current: [SkeletonPoint], reference: [SkeletonPoint]) -> Double {
        guard !current.isEmpty && !reference.isEmpty else { return 0 }

        // 计算关节角度的余弦相似度
        var totalSimilarity = 0.0
        var count = 0

        for refPoint in reference {
            if let curPoint = current.first(where: { $0.name == refPoint.name }) {
                // 计算位置相似度
                let dx = curPoint.x - refPoint.x
                let dy = curPoint.y - refPoint.y
                let distance = sqrt(dx * dx + dy * dy)
                let similarity = max(0, 1 - distance)
                totalSimilarity += similarity
                count += 1
            }
        }

        return count > 0 ? (totalSimilarity / Double(count)) * 100 : 0
    }
}
