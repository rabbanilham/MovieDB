#if DEBUG
import SnapKit
import UIKit

// MARK: - Main Debugger View Controller

final class NetworkDebuggerViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchResultsUpdating {
    private let segmentedControl = UISegmentedControl(items: ["HTTP Requests", "WebSocket"])
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let searchController = UISearchController(searchResultsController: nil)
    private let emptyLabel = UILabel()

    private var filterQuery: String = ""

    private var filteredHTTPRecords: [HTTPDebugRecord] {
        let all = NetworkDebuggerStore.shared.httpRecords
        if filterQuery.isEmpty { return all }
        return all.filter {
            $0.url.absoluteString.localizedCaseInsensitiveContains(filterQuery) ||
                $0.method.localizedCaseInsensitiveContains(filterQuery) ||
                String($0.responseStatusCode ?? 0).contains(filterQuery)
        }
    }

    private var wsSessionsList: [WebSocketSessionDebugRecord] {
        Array(NetworkDebuggerStore.shared.wsSessions.values).sorted(by: { $0.startedAt > $1.startedAt })
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Network Debugger"
        view.backgroundColor = .systemGroupedBackground

        setupNav()
        setupUI()

        NetworkDebuggerStore.shared.onUpdate = { [weak self] in
            self?.updateBadgeTitles()
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }
        updateBadgeTitles()
        updateEmptyState()
    }

    private func setupNav() {
        let closeItem = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            style: .plain,
            target: self,
            action: #selector(handleClose)
        )
        closeItem.accessibilityLabel = "Tutup"

        let clearItem = UIBarButtonItem(
            image: UIImage(systemName: "trash"),
            style: .plain,
            target: self,
            action: #selector(handleClear)
        )
        clearItem.tintColor = .systemRed
        clearItem.accessibilityLabel = "Bersihkan"

        navigationItem.leftBarButtonItem = closeItem
        navigationItem.rightBarButtonItem = clearItem

        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Cari URL, method, atau status..."
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func setupUI() {
        view.addSubviews(segmentedControl, tableView, emptyLabel)
        
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(handleTabChanged), for: .valueChanged)
        segmentedControl.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(34)
        }

        tableView.backgroundColor = .clear
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(HTTPRecordCell.self, forCellReuseIdentifier: "HTTPCell")
        tableView.register(WebSocketSessionCell.self, forCellReuseIdentifier: "WSCell")
        tableView.snp.makeConstraints { make in
            make.top.equalTo(segmentedControl.snp.bottom).offset(8)
            make.leading.trailing.bottom.equalToSuperview()
        }

        emptyLabel.text = "Belum ada log network request"
        emptyLabel.font = .systemFont(ofSize: 14, weight: .medium)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.snp.makeConstraints { make in
            make.center.equalTo(tableView)
            make.leading.trailing.equalToSuperview().inset(32)
        }
    }

    private func updateBadgeTitles() {
        let httpCount = NetworkDebuggerStore.shared.httpRecords.count
        let wsCount = NetworkDebuggerStore.shared.wsSessions.count
        segmentedControl.setTitle("HTTP (\(httpCount))", forSegmentAt: 0)
        segmentedControl.setTitle("WebSocket (\(wsCount))", forSegmentAt: 1)
    }

    private func updateEmptyState() {
        let count = segmentedControl.selectedSegmentIndex == 0 ? filteredHTTPRecords.count : wsSessionsList.count
        emptyLabel.isHidden = count > 0
        if count == 0 {
            if !filterQuery.isEmpty {
                emptyLabel.text = "Tidak ada hasil untuk \"\(filterQuery)\""
            } else {
                emptyLabel.text = segmentedControl.selectedSegmentIndex == 0 ? "Belum ada HTTP request yang tercatat" : "Belum ada sesi WebSocket yang tercatat"
            }
        }
    }

    @objc private func handleTabChanged() {
        tableView.reloadData()
        updateEmptyState()
    }

    @objc private func handleClose() {
        dismiss(animated: true)
    }

    @objc private func handleClear() {
        let alert = UIAlertController(title: "Hapus Log", message: "Yakin ingin menghapus semua rekaman network?", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Hapus Semua", style: .destructive) { [weak self] _ in
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            NetworkDebuggerStore.shared.clearAll()
            self?.updateBadgeTitles()
            self?.tableView.reloadData()
            self?.updateEmptyState()
        })
        alert.addAction(UIAlertAction(title: "Batal", style: .cancel))
        present(alert, animated: true)
    }

    func updateSearchResults(for searchController: UISearchController) {
        filterQuery = searchController.searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        tableView.reloadData()
        updateEmptyState()
    }

    // MARK: - UITableViewDataSource & Delegate

    func numberOfSections(in tableView: UITableView) -> Int { 1 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if segmentedControl.selectedSegmentIndex == 0 {
            return filteredHTTPRecords.count
        } else {
            return wsSessionsList.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if segmentedControl.selectedSegmentIndex == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "HTTPCell", for: indexPath) as! HTTPRecordCell
            cell.configure(with: filteredHTTPRecords[indexPath.row])
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "WSCell", for: indexPath) as! WebSocketSessionCell
            cell.configure(with: wsSessionsList[indexPath.row])
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        if segmentedControl.selectedSegmentIndex == 0 {
            let record = filteredHTTPRecords[indexPath.row]
            let detailVC = HTTPRequestDetailViewController(record: record)
            navigationController?.pushViewController(detailVC, animated: true)
        } else {
            let session = wsSessionsList[indexPath.row]
            let detailVC = WebSocketDetailViewController(session: session)
            navigationController?.pushViewController(detailVC, animated: true)
        }
    }
}
#endif
