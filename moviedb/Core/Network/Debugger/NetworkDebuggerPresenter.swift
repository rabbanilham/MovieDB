#if DEBUG
import UIKit

// MARK: - Presenter

@MainActor
final class NetworkDebuggerPresenter {
    static let shared = NetworkDebuggerPresenter()
    private weak var currentDebuggerNav: UINavigationController?

    func toggle() {
        if let current = currentDebuggerNav, current.presentingViewController != nil {
            current.dismiss(animated: true)
            currentDebuggerNav = nil
            return
        }
        present()
    }

    func present() {
        guard let topVC = findTopViewController() else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let debuggerVC = NetworkDebuggerViewController()
        let nav = UINavigationController(rootViewController: debuggerVC)
        nav.modalPresentationStyle = .pageSheet
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        currentDebuggerNav = nav
        topVC.present(nav, animated: true)
    }

    private func findTopViewController() -> UIViewController? {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { !($0 is NetworkDebugChipWindow) && ($0.isKeyWindow || $0.rootViewController != nil) }) else { return nil }

        var top = window.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }
}
#endif
