import SwiftUI
import AVFoundation

struct CameraView: UIViewRepresentable {
    let frameHandler: FrameHandler

    func makeUIView(context: Context) -> UIView {
        let view = CameraPreview(frame: .zero)
        view.session = frameHandler.captureSession
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) { }
}


// MARK: - Preview Layer Backing View
final class CameraPreview: UIView {
    var session: AVCaptureSession? {
        get { previewLayer.session }
        set { previewLayer.session = newValue }
    }

    private var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }

    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }
}
