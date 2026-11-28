#if DEBUG
import SnapKit
import UIKit

// MARK: - Cells

final class HTTPRecordCell: UITableViewCell {
    private let methodBadge = UILabel()
    private let statusBadge = UILabel()
    private let pathLabel = UILabel()
    private let metaLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .secondarySystemGroupedBackground
        accessoryType = .disclosureIndicator

        methodBadge.font = .systemFont(ofSize: 11, weight: .bold)
        methodBadge.textColor = .white
        methodBadge.textAlignment = .center
        methodBadge.layer.cornerRadius = 6
        methodBadge.clipsToBounds = true

        statusBadge.font = .systemFont(ofSize: 11, weight: .bold)
        statusBadge.textAlignment = .center
        statusBadge.layer.cornerRadius = 6
        statusBadge.clipsToBounds = true

        pathLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        pathLabel.textColor = .label
        pathLabel.lineBreakMode = .byTruncatingMiddle

        metaLabel.font = .systemFont(ofSize: 12, weight: .regular)
        metaLabel.textColor = .secondaryLabel

        contentView.addSubviews(methodBadge, pathLabel, statusBadge, metaLabel)

        methodBadge.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(12)
            make.leading.equalToSuperview().inset(12)
            make.width.equalTo(54)
            make.height.equalTo(22)
        }

        pathLabel.snp.makeConstraints { make in
            make.centerY.equalTo(methodBadge)
            make.leading.equalTo(methodBadge.snp.trailing).offset(10)
            make.trailing.lessThanOrEqualTo(statusBadge.snp.leading).offset(-8)
        }

        statusBadge.snp.makeConstraints { make in
            make.centerY.equalTo(methodBadge)
            make.trailing.equalToSuperview().inset(8)
            make.width.greaterThanOrEqualTo(42)
            make.height.equalTo(22)
        }

        metaLabel.snp.makeConstraints { make in
            make.top.equalTo(methodBadge.snp.bottom).offset(6)
            make.leading.equalTo(methodBadge)
            make.trailing.equalToSuperview().inset(12)
            make.bottom.equalToSuperview().inset(12)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with record: HTTPDebugRecord) {
        methodBadge.text = record.method
        switch record.method {
        case "GET":
            methodBadge.backgroundColor = .systemBlue
        case "POST":
            methodBadge.backgroundColor = .systemOrange
        case "PUT", "PATCH":
            methodBadge.backgroundColor = .systemPurple
        case "DELETE":
            methodBadge.backgroundColor = .systemRed
        default:
            methodBadge.backgroundColor = .systemGray
        }

        let fullPath = record.url.query.map { "\(record.url.path)?\($0)" } ?? record.url.path
        pathLabel.text = fullPath.isEmpty ? "/" : fullPath

        if let status = record.responseStatusCode {
            statusBadge.text = "\(status)"
            if (200 ..< 300).contains(status) {
                statusBadge.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.18)
                statusBadge.textColor = .systemGreen
            } else {
                statusBadge.backgroundColor = UIColor.systemRed.withAlphaComponent(0.18)
                statusBadge.textColor = .systemRed
            }
        } else if record.errorDescription != nil {
            statusBadge.text = "ERR"
            statusBadge.backgroundColor = UIColor.systemRed.withAlphaComponent(0.18)
            statusBadge.textColor = .systemRed
        } else {
            statusBadge.text = "..."
            statusBadge.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.18)
            statusBadge.textColor = .systemOrange
        }

        metaLabel.text = "\(record.formattedTimestamp) • \(record.formattedDuration) • \(record.formattedSize)"
    }
}

final class WebSocketSessionCell: UITableViewCell {
    private let namespaceLabel = UILabel()
    private let statusPill = UILabel()
    private let detailLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .secondarySystemGroupedBackground
        accessoryType = .disclosureIndicator

        namespaceLabel.font = .systemFont(ofSize: 15, weight: .bold)
        namespaceLabel.textColor = .label

        statusPill.font = .systemFont(ofSize: 11, weight: .bold)
        statusPill.layer.cornerRadius = 6
        statusPill.clipsToBounds = true
        statusPill.textAlignment = .center

        detailLabel.font = .systemFont(ofSize: 12, weight: .regular)
        detailLabel.textColor = .secondaryLabel

        contentView.addSubviews(namespaceLabel, statusPill, detailLabel)

        namespaceLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(12)
            make.leading.equalToSuperview().inset(12)
            make.trailing.lessThanOrEqualTo(statusPill.snp.leading).offset(-8)
        }

        statusPill.snp.makeConstraints { make in
            make.centerY.equalTo(namespaceLabel)
            make.trailing.equalToSuperview().inset(8)
            make.width.greaterThanOrEqualTo(80)
            make.height.equalTo(22)
        }

        detailLabel.snp.makeConstraints { make in
            make.top.equalTo(namespaceLabel.snp.bottom).offset(6)
            make.leading.equalTo(namespaceLabel)
            make.trailing.equalToSuperview().inset(12)
            make.bottom.equalToSuperview().inset(12)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with session: WebSocketSessionDebugRecord) {
        namespaceLabel.text = session.namespace
        statusPill.text = session.status.uppercased()

        if session.status.lowercased() == "connected" {
            statusPill.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.18)
            statusPill.textColor = .systemGreen
        } else {
            statusPill.backgroundColor = UIColor.systemGray.withAlphaComponent(0.18)
            statusPill.textColor = .secondaryLabel
        }

        detailLabel.text = "Dimulai: \(session.formattedStartTime) • \(session.messageCount) pesan (\(session.inCount) in, \(session.outCount) out)"
    }
}

final class WebSocketMessageCell: UITableViewCell {
    private let directionBadge = UILabel()
    private let eventLabel = UILabel()
    private let timestampLabel = UILabel()
    private let payloadPreview = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .secondarySystemGroupedBackground
        accessoryType = .disclosureIndicator

        directionBadge.font = .systemFont(ofSize: 10, weight: .bold)
        directionBadge.textAlignment = .center
        directionBadge.layer.cornerRadius = 6
        directionBadge.clipsToBounds = true

        eventLabel.font = .systemFont(ofSize: 14, weight: .bold)
        eventLabel.textColor = .label

        timestampLabel.font = .systemFont(ofSize: 11, weight: .regular)
        timestampLabel.textColor = .secondaryLabel

        payloadPreview.font = UIFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        payloadPreview.textColor = .secondaryLabel
        payloadPreview.numberOfLines = 2

        contentView.addSubviews(directionBadge, eventLabel, timestampLabel, payloadPreview)

        directionBadge.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(10)
            make.leading.equalToSuperview().inset(12)
            make.width.equalTo(44)
            make.height.equalTo(20)
        }

        eventLabel.snp.makeConstraints { make in
            make.centerY.equalTo(directionBadge)
            make.leading.equalTo(directionBadge.snp.trailing).offset(8)
            make.trailing.lessThanOrEqualTo(timestampLabel.snp.leading).offset(-8)
        }

        timestampLabel.snp.makeConstraints { make in
            make.centerY.equalTo(directionBadge)
            make.trailing.equalToSuperview().inset(8)
        }

        payloadPreview.snp.makeConstraints { make in
            make.top.equalTo(directionBadge.snp.bottom).offset(6)
            make.leading.equalTo(directionBadge)
            make.trailing.equalToSuperview().inset(12)
            make.bottom.equalToSuperview().inset(10)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(with message: WebSocketMessageDebugRecord) {
        directionBadge.text = message.direction.rawValue
        if message.direction == .inbound {
            directionBadge.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.18)
            directionBadge.textColor = .systemGreen
        } else {
            directionBadge.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.18)
            directionBadge.textColor = .systemOrange
        }

        eventLabel.text = message.eventName
        timestampLabel.text = message.formattedTimestamp
        payloadPreview.text = message.payload
    }
}
#endif
