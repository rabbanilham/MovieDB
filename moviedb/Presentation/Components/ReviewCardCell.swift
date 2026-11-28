//
//  ReviewCardCell.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit
import SnapKit
import Kingfisher

final class ReviewCardCell: UITableViewCell {
    static let reuseIdentifier = "ReviewCardCell"
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 14
        view.layer.masksToBounds = true
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.separator.withAlphaComponent(0.2).cgColor
        return view
    }()
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        imageView.layer.cornerRadius = 20
        return imageView
    }()
    
    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()
    
    let ratingBadge = RatingBadgeView()
    
    let contentTextView: UITextView = {
        let tv = UITextView()
        tv.font = .systemFont(ofSize: 14, weight: .regular)
        tv.textColor = .label
        tv.backgroundColor = .clear
        tv.isEditable = false
        tv.isScrollEnabled = false
        tv.textContainerInset = .zero
        tv.textContainer.lineFragmentPadding = 0
        tv.textContainer.maximumNumberOfLines = 3
        tv.textContainer.lineBreakMode = .byTruncatingTail
        return tv
    }()
    
    lazy var showMoreButton: UIButton = {
        let button = UIButton(type: .system)
        button.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        button.tintColor = .systemRed
        button.contentHorizontalAlignment = .leading
        button.addTarget(self, action: #selector(didTapShowMore), for: .touchUpInside)
        return button
    }()
    
    var onToggleExpand: (() -> Void)?
    private var isExpanded: Bool = false
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }
    
    private func setupViews() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubviews(
            avatarImageView,
            authorLabel,
            dateLabel,
            ratingBadge,
            contentTextView,
            showMoreButton
        )
        
        containerView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(6)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        avatarImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.top.equalToSuperview().offset(12)
            make.width.height.equalTo(40)
        }
        
        ratingBadge.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-12)
            make.top.equalToSuperview().offset(12)
        }
        
        authorLabel.snp.makeConstraints { make in
            make.top.equalTo(avatarImageView.snp.top)
            make.leading.equalTo(avatarImageView.snp.trailing).offset(10)
            make.trailing.lessThanOrEqualTo(ratingBadge.snp.leading).offset(-8)
        }
        
        dateLabel.snp.makeConstraints { make in
            make.top.equalTo(authorLabel.snp.bottom).offset(2)
            make.leading.equalTo(authorLabel.snp.leading)
        }
        
        contentTextView.snp.makeConstraints { make in
            make.top.equalTo(avatarImageView.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(12)
        }
        
        showMoreButton.snp.makeConstraints { make in
            make.top.equalTo(contentTextView.snp.bottom).offset(6)
            make.leading.equalToSuperview().offset(12)
            make.bottom.equalToSuperview().offset(-10)
            make.height.equalTo(22)
        }
    }
    
    @objc private func didTapShowMore() {
        onToggleExpand?()
    }
    
    func configure(with review: ReviewEntity, isExpanded: Bool = false, onToggleExpand: (() -> Void)? = nil) {
        self.isExpanded = isExpanded
        self.onToggleExpand = onToggleExpand
        
        authorLabel.text = review.authorDetails?.displayName ?? review.author
        dateLabel.text = review.formattedDate
        contentTextView.text = review.content
        ratingBadge.configure(with: review.authorDetails?.rating)
        
        avatarImageView.kf.setImage(
            with: review.authorDetails?.avatarURL,
            placeholder: UIImage(systemName: "person.circle.fill")
        )
        
        setExpanded(isExpanded)
    }
    
    func setExpanded(_ expanded: Bool) {
        self.isExpanded = expanded
        contentTextView.textContainer.maximumNumberOfLines = expanded ? 0 : 3
        showMoreButton.setTitle(expanded ? "Show Less" : "Show More", for: .normal)
        contentTextView.layoutManager.invalidateLayout(forCharacterRange: NSRange(location: 0, length: contentTextView.textStorage.length), actualCharacterRange: nil)
        contentTextView.invalidateIntrinsicContentSize()
        contentView.setNeedsLayout()
        contentView.layoutIfNeeded()
    }
}
