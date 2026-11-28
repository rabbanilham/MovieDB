//
//  GenreCell.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit
import SnapKit

final class GenreCell: UITableViewCell {
    static let reuseIdentifier = "GenreCell"
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }
    
    private func setupViews() {
        backgroundColor = .secondarySystemGroupedBackground
        accessoryType = .disclosureIndicator
        
        contentView.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-8)
            make.centerY.equalToSuperview()
        }
    }
    
    func configure(with genre: GenreEntity) {
        titleLabel.text = genre.name
    }
}
