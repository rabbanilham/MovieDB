//
//  StateView.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit
import SnapKit

final class StateView: UIView {
    
    var onRetry: (() -> Void)?
    
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private lazy var retryButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Try Again"
        config.image = UIImage(systemName: "arrow.clockwise")
        config.imagePadding = 6
        config.baseBackgroundColor = .systemRed
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        
        let button = UIButton(configuration: config)
        button.addTarget(self, action: #selector(didTapRetry), for: .touchUpInside)
        return button
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        return stack
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }
    
    private func setupViews() {
        backgroundColor = .systemBackground
        addSubview(stackView)
        stackView.addArrangedSubviews(iconImageView, titleLabel, messageLabel, retryButton)
        
        iconImageView.snp.makeConstraints { make in
            make.width.height.equalTo(60)
        }
        
        retryButton.snp.makeConstraints { make in
            make.height.equalTo(44)
            make.width.greaterThanOrEqualTo(140)
        }
        
        stackView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(32)
            make.trailing.lessThanOrEqualToSuperview().offset(-32)
        }
    }
    
    func showError(title: String = "Something went wrong", message: String, onRetry: (() -> Void)? = nil) {
        self.isHidden = false
        self.onRetry = onRetry
        iconImageView.image = UIImage(systemName: "wifi.exclamationmark")
        iconImageView.tintColor = .systemRed
        titleLabel.text = title
        messageLabel.text = message
        retryButton.isHidden = (onRetry == nil)
    }
    
    func showEmpty(title: String = "No Results Found", message: String) {
        self.isHidden = false
        self.onRetry = nil
        iconImageView.image = UIImage(systemName: "film")
        iconImageView.tintColor = .secondaryLabel
        titleLabel.text = title
        messageLabel.text = message
        retryButton.isHidden = true
    }
    
    @objc private func didTapRetry() {
        onRetry?()
    }
}
