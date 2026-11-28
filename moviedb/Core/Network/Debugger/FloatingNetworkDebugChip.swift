#if DEBUG
import SnapKit
import UIKit

// MARK: - Inset Label for Dynamic Count Badge

final class InsetLabel: UILabel {
    var textInsets = UIEdgeInsets(top: 2, left: 6, bottom: 2, right: 6)
    
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: textInsets))
    }
    
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: max(20, ceil(size.width) + textInsets.left + textInsets.right),
            height: 18
        )
    }
}

// MARK: - Floating Chip View (UIControl for instant, reliable native tap handling)

final class FloatingNetworkDebugChip: UIControl {
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterialDark))
    private let iconImageView = UIImageView()
    let countBadge = InsetLabel()
    
    private var isDragging = false
    
    override var isHighlighted: Bool {
        didSet {
            guard !isDragging else { return }
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.94, y: 0.94) : .identity
                self.alpha = self.isHighlighted ? 0.85 : 1.0
            }
        }
    }
    
    override var intrinsicContentSize: CGSize {
        let badgeWidth = countBadge.intrinsicContentSize.width
        return CGSize(width: 42 + badgeWidth, height: 36)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupInteractions()
        updateBadge()
        
        // Listen to store updates
        let existingUpdate = NetworkDebuggerStore.shared.onUpdate
        NetworkDebuggerStore.shared.onUpdate = { [weak self] in
            existingUpdate?()
            self?.updateBadge()
        }
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }
    
    private func setupUI() {
        backgroundColor = .clear
        layer.cornerRadius = 18
        clipsToBounds = false
        isUserInteractionEnabled = true
        
        // Shadow for floating elevation
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.35
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        
        // Blur background with border (isUserInteractionEnabled = false so touches hit self directly)
        blurView.layer.cornerRadius = 18
        blurView.layer.masksToBounds = true
        blurView.layer.borderColor = UIColor.white.withAlphaComponent(0.22).cgColor
        blurView.layer.borderWidth = 1.0
        blurView.isUserInteractionEnabled = false
        addSubview(blurView)
        blurView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // Content Stack
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 6
        stack.isUserInteractionEnabled = false
        blurView.contentView.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.bottom.equalToSuperview().inset(6)
        }
        
        // Icon
        iconImageView.image = UIImage(systemName: "antenna.radiowaves.left.and.right")
        iconImageView.tintColor = .systemRed
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.isUserInteractionEnabled = false
        iconImageView.snp.makeConstraints { make in
            make.size.equalTo(16)
        }
        
        // Count Badge
        countBadge.font = .systemFont(ofSize: 10, weight: .bold)
        countBadge.textColor = .white
        countBadge.textAlignment = .center
        countBadge.backgroundColor = UIColor.systemRed.withAlphaComponent(0.35)
        countBadge.layer.cornerRadius = 9
        countBadge.clipsToBounds = true
        countBadge.isUserInteractionEnabled = false
        countBadge.setContentHuggingPriority(.required, for: .horizontal)
        countBadge.setContentCompressionResistancePriority(.required, for: .horizontal)
        countBadge.snp.makeConstraints { make in
            make.height.equalTo(18)
        }
        
        stack.addArrangedSubviews(iconImageView, countBadge)
    }
    
    private func setupInteractions() {
        addTarget(self, action: #selector(handleTap), for: .touchUpInside)
        
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        panGesture.cancelsTouchesInView = true
        addGestureRecognizer(panGesture)
    }
    
    @objc private func handleTap() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        NetworkDebuggerPresenter.shared.toggle()
    }
    
    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        guard let superview = self.superview else { return }
        let translation = recognizer.translation(in: superview)
        
        switch recognizer.state {
        case .began:
            isDragging = true
            UIView.animate(withDuration: 0.15) {
                self.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
                self.alpha = 1.0
            }
        case .changed:
            center = CGPoint(x: center.x + translation.x, y: center.y + translation.y)
            recognizer.setTranslation(.zero, in: superview)
        case .ended, .cancelled:
            isDragging = false
            snapToNearestEdge(in: superview)
        default:
            break
        }
    }
    
    private func snapToNearestEdge(in container: UIView) {
        let safeArea = container.safeAreaInsets
        let bounds = container.bounds
        
        let chipHeight: CGFloat = 36
        
        let isLeftSide = center.x < bounds.width / 2
        let minY: CGFloat = safeArea.top + 8
        let maxY: CGFloat = bounds.height - safeArea.bottom - chipHeight - 8
        let targetY = min(max(frame.origin.y, minY), maxY)
        let topOffset = targetY - safeArea.top
        
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        
        snp.remakeConstraints { make in
            make.top.equalTo(container.safeAreaLayoutGuide).offset(topOffset)
            if isLeftSide {
                make.leading.equalTo(container.safeAreaLayoutGuide).offset(16)
            } else {
                make.trailing.equalTo(container.safeAreaLayoutGuide).offset(-16)
            }
            make.height.equalTo(chipHeight)
        }
        
        UIView.animate(
            withDuration: 0.35,
            delay: 0,
            usingSpringWithDamping: 0.75,
            initialSpringVelocity: 0.5,
            options: [.curveEaseOut, .allowUserInteraction]
        ) {
            self.transform = .identity
            container.layoutIfNeeded()
        }
    }
    
    func updateBadge() {
        let count = NetworkDebuggerStore.shared.httpRecords.count
        countBadge.text = count > 99 ? "99+" : "\(count)"
        countBadge.invalidateIntrinsicContentSize()
        invalidateIntrinsicContentSize()
        
        // Subtle pulse animation when count updates
        if !isDragging {
            UIView.animate(withDuration: 0.12, animations: {
                self.countBadge.transform = CGAffineTransform(scaleX: 1.25, y: 1.25)
            }) { _ in
                UIView.animate(withDuration: 0.12) {
                    self.countBadge.transform = .identity
                }
            }
            UIView.animate(withDuration: 0.2) {
                self.superview?.layoutIfNeeded()
            }
        }
    }
}

// MARK: - Pass-Through Window

final class NetworkDebugChipWindow: UIWindow {
    private(set) weak var chipView: FloatingNetworkDebugChip?
    
    override var canBecomeKey: Bool { false }
    
    override init(windowScene: UIWindowScene) {
        super.init(windowScene: windowScene)
        self.frame = windowScene.coordinateSpace.bounds
        self.windowLevel = .statusBar + 50
        self.backgroundColor = .clear
        
        let rootVC = FloatingChipViewController()
        self.rootViewController = rootVC
        self.chipView = rootVC.chipView
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hitView = super.hitTest(point, with: event)
        // If the touch hits the window or rootViewController's blank view, pass through to underlying app!
        if hitView == self || hitView == rootViewController?.view {
            return nil
        }
        // If the touch hits the chip or its subviews, return chipView directly
        if let chip = chipView, (hitView == chip || hitView?.isDescendant(of: chip) == true) {
            return chip
        }
        return hitView
    }
}

// MARK: - Floating Chip View Controller

final class FloatingChipViewController: UIViewController {
    let chipView = FloatingNetworkDebugChip()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        view.addSubview(chipView)
        setupConstraints()
    }
    
    private func setupConstraints() {
        chipView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-16)
            make.height.equalTo(36)
        }
    }
}
#endif
