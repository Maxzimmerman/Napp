import Vision
import CoreVideo
import CoreGraphics
import QuartzCore

class SleepDetector {

    private let requiredClosedDuration: TimeInterval = 10.0
    private var lastOpenTime = CACurrentMediaTime()
    private var isAsleep = false

    private lazy var request = VNDetectFaceLandmarksRequest()

    var onAsleep: (() -> Void)?
    var onAwake: (() -> Void)?

    func process(_ cgImage: CGImage) {
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        try? handler.perform([request])

        guard let result = request.results?.first as? VNFaceObservation,
              let landmarks = result.landmarks,
              let left = landmarks.leftEye,
              let right = landmarks.rightEye else {
            markAwake()
            return
        }

        let leftOpen = isEyeOpen(left)
        let rightOpen = isEyeOpen(right)

        if leftOpen && rightOpen {
            markAwake()
        } else {
            evaluateClosed()
        }
    }

    private func isEyeOpen(_ region: VNFaceLandmarkRegion2D) -> Bool {
        guard region.pointCount >= 4 else { return true }

        let pts = region.normalizedPoints
        let left = pts.min(by: {$0.x < $1.x})!
        let right = pts.max(by: {$0.x < $1.x})!
        let top = pts.max(by: {$0.y < $1.y})!
        let bottom = pts.min(by: {$0.y < $1.y})!

        let width = right.x - left.x
        let height = top.y - bottom.y
        let ratio = height / width

        return ratio > 0.15
    }

    private func evaluateClosed() {
        let now = CACurrentMediaTime()
        if (now - lastOpenTime) >= requiredClosedDuration {
            if !isAsleep {
                isAsleep = true
                onAsleep?()
            }
        }
    }

    private func markAwake() {
        lastOpenTime = CACurrentMediaTime()
        if isAsleep {
            isAsleep = false
            onAwake?()
        }
    }
}

