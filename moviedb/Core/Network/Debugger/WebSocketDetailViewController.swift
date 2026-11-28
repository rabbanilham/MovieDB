#if DEBUG
import SnapKit
import UIKit

// MARK: - WebSocket Detail View Controller (Live Chronological Stream)

final class WebSocketDetailViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private var session: WebSocketSessionDebugRecord
    private let filterSegmented = UISegmentedControl(items: ["Semua", "Masuk (IN)", "Keluar (OUT)"])
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)

    private var filteredMessages: [WebSocketMessageDebugRecord] {
        switch filterSegmented.selectedSegmentIndex {
        case 1:
            return session.messages.filter { $0.direction == .inbound }
        case 2:
            return session.messages.filter { $0.direction == .outbound }
        default:
            return session.messages
        }
    }

    init(session: WebSocketSessionDebugRecord) {
        self.session = session
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = session.namespace
        view.backgroundColor = .systemGroupedBackground

        setupHeaderAndUI()

        NetworkDebuggerStore.shared.onUpdate = { [weak self] in
            guard let self, let updated = NetworkDebuggerStore.shared.wsSessions[self.session.id] else { return }
            self.session = updated
            self.tableView.reloadData()
        }
    }

    private func setupHeaderAndUI() {
        view.addSubviews(filterSegmented, tableView)
        filterSegmented.selectedSegmentIndex = 0
        filterSegmented.addTarget(self, action: #selector(handleFilterChanged), for: .valueChanged)
        filterSegmented.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(34)
        }

        tableView.backgroundColor = .clear
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(WebSocketMessageCell.self, forCellReuseIdentifier: "WSMessageCell")
        tableView.snp.makeConstraints { make in
            make.top.equalTo(filterSegmented.snp.bottom).offset(8)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }

    @objc private func handleFilterChanged() {
        tableView.reloadData()
    }

    // MARK: - TableView

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredMessages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "WSMessageCell", for: indexPath) as! WebSocketMessageCell
        let msg = filteredMessages[filteredMessages.count - 1 - indexPath.row] // reverse chronological
        cell.configure(with: msg)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let msg = filteredMessages[filteredMessages.count - 1 - indexPath.row]
        let inspector = WebSocketPayloadInspectorViewController(message: msg)
        let nav = UINavigationController(rootViewController: inspector)
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(nav, animated: true)
    }
}

// MARK: - WebSocket Payload Inspector Sheet

final class WebSocketPayloadInspectorViewController: UIViewController {
    private let message: WebSocketMessageDebugRecord

    init(message: WebSocketMessageDebugRecord) {
        self.message = message
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = message.eventName
        view.backgroundColor = .systemGroupedBackground

        let closeItem = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            style: .plain,
            target: self,
            action: #selector(handleClose)
        )
        navigationItem.leftBarButtonItem = closeItem

        let copyItem = UIBarButtonItem(
            title: "Salin",
            style: .plain,
            target: self,
            action: #selector(handleCopy)
        )
        navigationItem.rightBarButtonItem = copyItem

        let textView = UITextView()
        textView.text = message.payload
        textView.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        textView.textColor = .label
        textView.backgroundColor = .secondarySystemGroupedBackground
        textView.layer.cornerRadius = 12
        textView.isEditable = false
        view.addSubview(textView)
        textView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide).inset(16)
        }
    }

    @objc private func handleClose() {
        dismiss(animated: true)
    }

    @objc private func handleCopy() {
        UIPasteboard.general.string = message.payload
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
#endif
