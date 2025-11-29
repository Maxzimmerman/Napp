import AVFoundation
import CoreImage
import SwiftUI

class FrameHandler: NSObject, ObservableObject {
    @Published var frame: CGImage?

    let captureSession = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "sessionQueue")
    private let context = CIContext()

    private var permissionGranted = false

    override init() {
        super.init()
        checkPermission()
    }

    // MARK: - Permissions
    private func checkPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            permissionGranted = true
            setupAndStartSession()

        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.permissionGranted = granted
                    if granted {
                        self?.setupAndStartSession()
                    }
                }
            }

        default:
            permissionGranted = false
        }
    }

    private func setupAndStartSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            self.setupCaptureSession()
            self.captureSession.startRunning()
        }
    }

    // MARK: - Capture Session Setup
    private func setupCaptureSession() {
        guard permissionGranted else { return }

        captureSession.beginConfiguration()
        captureSession.sessionPreset = .high

        // 1. Use correct front camera
        guard let videoDevice = AVCaptureDevice.default(
            .builtInWideAngleCamera,
            for: .video,
            position: .front
        ) else {
            print("No front wide-angle camera available.")
            captureSession.commitConfiguration()
            return
        }

        guard let videoDeviceInput = try? AVCaptureDeviceInput(device: videoDevice),
              captureSession.canAddInput(videoDeviceInput) else {
            print("Could not add camera input.")
            captureSession.commitConfiguration()
            return
        }

        captureSession.addInput(videoDeviceInput)

        // 2. Video output
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.videoSettings = [
            (kCVPixelBufferPixelFormatTypeKey as String):
                kCVPixelFormatType_32BGRA
        ]
        videoOutput.setSampleBufferDelegate(self,
                                            queue: DispatchQueue(label: "sampleBufferQueue"))

        guard captureSession.canAddOutput(videoOutput) else {
            print("Cannot add video output.")
            captureSession.commitConfiguration()
            return
        }

        captureSession.addOutput(videoOutput)

        // 3. Orientation (valid angle — not infinity)
        if let connection = videoOutput.connection(with: .video),
           connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90  // portrait
        }

        captureSession.commitConfiguration()
    }
}

// MARK: - Sample Buffer Delegate
extension FrameHandler: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection)
    {
        guard let cgImage = imageFromSampleBuffer(sampleBuffer: sampleBuffer) else {
            return
        }

        DispatchQueue.main.async { [weak self] in
            self?.frame = cgImage
        }
    }

    private func imageFromSampleBuffer(sampleBuffer: CMSampleBuffer) -> CGImage? {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return nil }

        var ciImage = CIImage(cvImageBuffer: imageBuffer)

        // Flip horizontally for front camera mirror effect
        ciImage = ciImage
            .transformed(by: CGAffineTransform(scaleX: -1, y: 1))
            .transformed(by: CGAffineTransform(translationX: ciImage.extent.width, y: 0))

        return context.createCGImage(ciImage, from: ciImage.extent)
    }
}
