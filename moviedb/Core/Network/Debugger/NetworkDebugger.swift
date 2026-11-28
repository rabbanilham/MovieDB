#if DEBUG
import UIKit

// MARK: - NetworkDebugger Coordinator

@MainActor
final class NetworkDebugger {
    private static var chipWindow: NetworkDebugChipWindow?
    
    static func setup(in windowScene: UIWindowScene) {
        let window = NetworkDebugChipWindow(windowScene: windowScene)
        window.frame = windowScene.coordinateSpace.bounds
        window.isHidden = false
        self.chipWindow = window
    }
    
    static func show() {
        NetworkDebuggerPresenter.shared.present()
    }
    
    static func toggle() {
        NetworkDebuggerPresenter.shared.toggle()
    }
}
#endif
