import SwiftUI

struct FrameView: View {
    @ObservedObject var controller: SleepController
    var image: CGImage?
    private let label = Text("Frame")

    var body: some View {
        ZStack {
            CameraView(frameHandler: controller.frameHandler)

            if controller.isAsleep {
                Text("😴 Asleep")
                    .font(.largeTitle)
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
            }
        }
    }
}

#Preview {
    FrameView(controller: SleepController(), image: nil)
}
