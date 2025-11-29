import SwiftUI
import Combine

class SleepController: ObservableObject {

    let frameHandler = FrameHandler()
    private let detector = SleepDetector()

    @Published var isAsleep = false

    init() {
        frameHandler.$frame
            .compactMap { $0 }
            .sink { [weak self] cg in
                self?.detector.process(cg)
            }
            .store(in: &cancellables)

        detector.onAsleep = { [weak self] in
            DispatchQueue.main.async {
                self?.isAsleep = true
                print("User fell asleep")
            }
        }

        detector.onAwake = { [weak self] in
            DispatchQueue.main.async {
                self?.isAsleep = false
                print("User woke up")
            }
        }
    }

    private var cancellables = Set<AnyCancellable>()
}

