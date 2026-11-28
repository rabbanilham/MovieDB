//
//  RatingBadgeView.swift
//  moviedb
//
//  Created by Bagas on 28/11/26.
//

import UIKit
import SnapKit

final class RatingBadgeView: UIView {
    
    private let starImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "star.fill"))
        imageView.tintColor = .systemYellow
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .bold)
        label.textColor = .systemYellow
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = UIColor.systemYellow.withAlphaComponent(0.15)
        layer.cornerRadius = 6
        layer.masksToBounds = true
        
        addSubviews(starImageView, ratingLabel)
        
        starImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(6)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(12)
        }
        
        ratingLabel.snp.makeConstraints { make in
            make.leading.equalTo(starImageView.snp.trailing).offset(4)
            make.trailing.equalToSuperview().offset(-6)
            make.centerY.equalToSuperview()
        }
        
        snp.makeConstraints { make in
            make.height.equalTo(24)
        }
    }
    
    func configure(with rating: Double?) {
        guard let rating = rating, rating > 0 else {
            isHidden = true
            return
        }
        isHidden = false
        ratingLabel.text = String(format: "%.1f", rating)
    }
    
    func configure(with text: String?) {
        guard let text = text, !text.isEmpty, text != "0", text != "0.0" else {
            isHidden = true
            return
        }
        isHidden = false
        ratingLabel.text = text
    }
}
