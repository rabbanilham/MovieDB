#if DEBUG
import SnapKit
import UIKit

// MARK: - HTTP Request Detail View Controller (2 Sections: Request & Response)

final class HTTPRequestDetailViewController: UIViewController {
    private let record: HTTPDebugRecord
    private let segmentedControl = UISegmentedControl(items: ["Request", "Response"])
    private let scrollView = UIScrollView()
    private let stackView = UIStackView()

    init(record: HTTPDebugRecord) {
        self.record = record
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = record.url.path.isEmpty ? "/" : record.url.path
        view.backgroundColor = .systemGroupedBackground

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "cURL",
            style: .plain,
            target: self,
            action: #selector(copyCurl)
        )
        navigationItem.rightBarButtonItem?.tintColor = .systemRed

        setupUI()
        renderContent()
    }

    private func setupUI() {
        view.addSubviews(segmentedControl, scrollView)
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(handleSectionChanged), for: .valueChanged)
        segmentedControl.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(34)
        }

        scrollView.alwaysBounceVertical = true
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(segmentedControl.snp.bottom).offset(12)
            make.leading.trailing.bottom.equalToSuperview()
        }

        scrollView.addSubview(stackView)
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
            make.width.equalTo(view.snp.width).offset(-32)
        }
    }

    @objc private func handleSectionChanged() {
        renderContent()
    }

    @objc private func copyCurl() {
        UIPasteboard.general.string = record.toCurlCommand()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        showToast(message: "cURL command disalin ke clipboard.")
    }

    private func showToast(message: String) {
        let toast = UILabel()
        toast.text = message
        toast.textColor = .white
        toast.font = .systemFont(ofSize: 13, weight: .medium)
        toast.textAlignment = .center
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.85)
        toast.layer.cornerRadius = 18
        toast.clipsToBounds = true
        toast.alpha = 0

        view.addSubview(toast)
        toast.snp.makeConstraints { make in
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-24)
            make.centerX.equalToSuperview()
            make.width.greaterThanOrEqualTo(240)
            make.height.equalTo(36)
        }

        UIView.animate(withDuration: 0.2, animations: {
            toast.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.25, delay: 1.5, options: [], animations: {
                toast.alpha = 0
            }) { _ in
                toast.removeFromSuperview()
            }
        }
    }

    private func renderContent() {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // Top Summary Card
        let summaryCard = UIView()
        summaryCard.backgroundColor = .secondarySystemGroupedBackground
        summaryCard.layer.cornerRadius = 14
        summaryCard.clipsToBounds = true

        let summaryStack = UIStackView()
        summaryStack.axis = .vertical
        summaryStack.spacing = 6
        summaryCard.addSubview(summaryStack)
        summaryStack.snp.makeConstraints { $0.edges.equalToSuperview().inset(14) }

        let urlLabel = UILabel()
        urlLabel.text = "\(record.method) \(record.url.absoluteString)"
        urlLabel.font = .systemFont(ofSize: 13, weight: .bold)
        urlLabel.textColor = .label
        urlLabel.numberOfLines = 0
        urlLabel.lineBreakMode = .byCharWrapping

        let statusText = record.responseStatusCode != nil ? "\(record.responseStatusCode!)" : (record.errorDescription ?? "In Flight")
        let metaLabel = UILabel()
        metaLabel.text = "Status: \(statusText) • Durasi: \(record.formattedDuration) • Ukuran: \(record.formattedSize)"
        metaLabel.font = .systemFont(ofSize: 12, weight: .regular)
        metaLabel.textColor = record.isSuccess ? .systemGreen : .systemRed

        summaryStack.addArrangedSubviews(urlLabel, metaLabel)

        stackView.addArrangedSubview(summaryCard)

        if segmentedControl.selectedSegmentIndex == 0 {
            renderRequestSection()
        } else {
            renderResponseSection()
        }
    }

    private func renderRequestSection() {
        // Headers Section
        let headersTitle = makeSectionTitle("REQUEST HEADERS (\(record.requestHeaders.count))")
        stackView.addArrangedSubview(headersTitle)

        let headersCard = makeKVCard(record.requestHeaders)
        stackView.addArrangedSubview(headersCard)

        // Body Section
        let bodyTitle = makeSectionTitle("REQUEST BODY")
        stackView.addArrangedSubview(bodyTitle)

        if let body = record.requestBody, let bodyString = formatDataAsJSON(body) {
            let bodyCard = makeCodeCard(text: bodyString)
            stackView.addArrangedSubview(bodyCard)
        } else {
            let emptyLabel = UILabel()
            emptyLabel.text = "(Tidak ada request body)"
            emptyLabel.font = .systemFont(ofSize: 13, weight: .regular)
            emptyLabel.textColor = .secondaryLabel
            stackView.addArrangedSubview(emptyLabel)
        }
    }

    private func renderResponseSection() {
        // Response Headers
        let headers = record.responseHeaders ?? [:]
        let headersTitle = makeSectionTitle("RESPONSE HEADERS (\(headers.count))")
        stackView.addArrangedSubview(headersTitle)

        let headersCard = makeKVCard(headers)
        stackView.addArrangedSubview(headersCard)

        // Response Body
        let bodyTitle = makeSectionTitle("RESPONSE BODY (\(record.formattedSize))")
        stackView.addArrangedSubview(bodyTitle)

        if let body = record.responseBody, let bodyString = formatDataAsJSON(body) {
            let bodyCard = makeCodeCard(text: bodyString)
            stackView.addArrangedSubview(bodyCard)
        } else if let error = record.errorDescription {
            let errorLabel = UILabel()
            errorLabel.text = "Error: \(error)"
            errorLabel.font = .systemFont(ofSize: 13, weight: .regular)
            errorLabel.textColor = .systemRed
            errorLabel.numberOfLines = 0
            errorLabel.lineBreakMode = .byCharWrapping
            stackView.addArrangedSubview(errorLabel)
        } else {
            let emptyLabel = UILabel()
            emptyLabel.text = "(Response body kosong)"
            emptyLabel.font = .systemFont(ofSize: 13, weight: .regular)
            emptyLabel.textColor = .secondaryLabel
            stackView.addArrangedSubview(emptyLabel)
        }
    }

    private func makeSectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 11, weight: .bold)
        label.textColor = .secondaryLabel
        return label
    }

    private func makeKVCard(_ kv: [String: String]) -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 14
        card.clipsToBounds = true

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        card.addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview().inset(14) }

        if kv.isEmpty {
            let empty = UILabel()
            empty.text = "(Kosong)"
            empty.font = .systemFont(ofSize: 12, weight: .regular)
            empty.textColor = .secondaryLabel
            stack.addArrangedSubview(empty)
            return card
        }

        for (k, v) in kv.sorted(by: { $0.key < $1.key }) {
            let itemStack = UIStackView()
            itemStack.axis = .vertical
            itemStack.spacing = 3

            let kLabel = UILabel()
            kLabel.text = k
            kLabel.font = .systemFont(ofSize: 11, weight: .bold)
            kLabel.textColor = .systemRed
            kLabel.numberOfLines = 0
            kLabel.lineBreakMode = .byCharWrapping

            let vLabel = UILabel()
            vLabel.text = v
            vLabel.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
            vLabel.textColor = .label
            vLabel.numberOfLines = 0
            vLabel.lineBreakMode = .byCharWrapping

            itemStack.addArrangedSubviews(kLabel, vLabel)
            stack.addArrangedSubview(itemStack)
        }
        return card
    }

    private func makeCodeCard(text: String) -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 14
        card.clipsToBounds = true

        let copyButton = UIButton(type: .system)
        copyButton.setTitle("Salin JSON", for: .normal)
        copyButton.titleLabel?.font = .systemFont(ofSize: 11, weight: .bold)
        copyButton.tintColor = .systemRed
        copyButton.addAction(UIAction { [weak self] _ in
            UIPasteboard.general.string = text
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            self?.showToast(message: "JSON disalin ke clipboard.")
        }, for: .touchUpInside)

        let textView = UITextView()
        textView.text = text
        textView.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        textView.textColor = .label
        textView.backgroundColor = .clear
        textView.isEditable = false
        textView.isScrollEnabled = false

        card.addSubviews(copyButton, textView)

        copyButton.snp.makeConstraints { make in
            make.top.trailing.equalToSuperview().inset(10)
            make.height.equalTo(24)
        }

        textView.snp.makeConstraints { make in
            make.top.equalTo(copyButton.snp.bottom).offset(4)
            make.leading.trailing.bottom.equalToSuperview().inset(10)
        }

        return card
    }

    private func formatDataAsJSON(_ data: Data) -> String? {
        if let json = try? JSONSerialization.jsonObject(with: data, options: []),
           JSONSerialization.isValidJSONObject(json),
           let pretty = try? JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted]),
           let str = String(data: pretty, encoding: .utf8) {
            return str
        }
        return String(data: data, encoding: .utf8)
    }
}
#endif
