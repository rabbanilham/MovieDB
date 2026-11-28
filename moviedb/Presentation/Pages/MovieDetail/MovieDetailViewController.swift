//
//  MovieDetailViewController.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit
import SnapKit
import Kingfisher

final class MovieDetailViewController: UIViewController {
    var presenter: MovieDetailPresenterProtocol?
    
    // MARK: - UI Components
    private lazy var scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.backgroundColor = .systemBackground
        sv.alwaysBounceVertical = true
        sv.contentInsetAdjustmentBehavior = .never
        sv.topEdgeEffect.style = .soft
        sv.contentInset.bottom = tabBarController?.tabBar.frame.height ?? 0
        return sv
    }()
    
    private let refreshControl = UIRefreshControl()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.color = .systemRed
        return indicator
    }()
    
    private lazy var stateView: StateView = {
        let view = StateView()
        view.isHidden = true
        return view
    }()
    
    private let contentView = UIView()
    
    // Backdrop & Poster
    private let backdropImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray6
        return iv
    }()
    
    private lazy var backdropGradient: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.clear.cgColor,
            UIColor.systemBackground.withAlphaComponent(0.8).cgColor,
            UIColor.systemBackground.cgColor
        ]
        gradient.locations = [0.0, 0.8, 1.0]
        return gradient
    }()
    
    private let posterImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        iv.layer.borderWidth = 2
        iv.layer.borderColor = UIColor.systemBackground.cgColor
        iv.backgroundColor = .systemGray5
        
        iv.layer.shadowColor = UIColor.black.cgColor
        iv.layer.shadowOpacity = 0.35
        iv.layer.shadowOffset = CGSize(width: 0, height: 6)
        iv.layer.shadowRadius = 8
        return iv
    }()
    
    // Header Info
    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    let taglineLabel: UILabel = {
        let label = UILabel()
        label.font = .italicSystemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    let headerStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 6
        return stack
    }()
    
    let metaStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 10
        stack.alignment = .center
        return stack
    }()
    
    let ratingBadge = RatingBadgeView()
    
    private let yearBadge: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let runtimeBadge: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    // Genres
    private let genresScrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsHorizontalScrollIndicator = false
        return sv
    }()
    
    private let genresContainerView = UIView()
    
    private let genresStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        return stack
    }()
    
    // Trailers & Videos Section
    let videosHeaderLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .label
        label.text = "Trailers & Videos"
        return label
    }()
    
    let videosScrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsHorizontalScrollIndicator = false
        sv.alwaysBounceHorizontal = false
        return sv
    }()
    
    let videosStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.alignment = .fill
        return stack
    }()
    
    let videosEmptyLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .secondaryLabel
        label.text = "No trailers or videos available for this movie."
        label.isHidden = true
        return label
    }()
    
    // Overview Section
    private let overviewHeaderLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .label
        label.text = "Overview"
        return label
    }()
    
    private let overviewTextLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    
    // Additional Details Section (Information TableView without separator & zero padding)
    private let detailsHeaderLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .label
        label.text = "Information"
        return label
    }()
    
    private var informationItems: [(title: String, value: String)] = []
    
    lazy var informationTableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.isScrollEnabled = false
        tv.delegate = self
        tv.dataSource = self
        tv.rowHeight = 32
        tv.register(InformationRowCell.self, forCellReuseIdentifier: InformationRowCell.reuseIdentifier)
        return tv
    }()
    
    // Reviews Section
    private let reviewsHeaderLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .label
        label.text = "User Reviews"
        return label
    }()
    
    let reviewsContainerStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        return stack
    }()
    
    private let reviewsEmptyLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .secondaryLabel
        label.text = "No user reviews yet for this movie."
        label.isHidden = true
        return label
    }()
    
    lazy var viewAllReviewsButton: UIButton = {
        var config = UIButton.Configuration.tinted()
        config.title = "Show All Reviews"
        config.image = UIImage(systemName: "bubble.left.and.bubble.right.fill")
        config.imagePadding = 6
        config.baseBackgroundColor = .systemRed
        config.baseForegroundColor = .systemRed
        config.cornerStyle = .capsule
        
        let button = UIButton(configuration: config)
        button.addTarget(self, action: #selector(didTapViewAllReviews), for: .touchUpInside)
        button.isHidden = true
        return button
    }()
    
    private var movieTitle: String?
    private var expandedDetailReviewIDs = Set<String>()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter?.viewDidLoad()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backdropGradient.frame = backdropImageView.bounds
        updateNavigationBarTitle()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.title = nil
        scrollView.delegate = self
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "square.and.arrow.up"),
            style: .plain,
            target: self,
            action: #selector(didTapShare)
        )
        
        view.addSubviews(scrollView, activityIndicator, stateView)
        
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        activityIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        stateView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        scrollView.addSubview(contentView)
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        
        setupContentView()
        
        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        scrollView.refreshControl = refreshControl
    }
    
    private func setupContentView() {
        contentView.addSubviews(
            backdropImageView,
            posterImageView,
            headerStackView,
            genresScrollView,
            videosHeaderLabel,
            videosScrollView,
            videosEmptyLabel,
            overviewHeaderLabel,
            overviewTextLabel,
            detailsHeaderLabel,
            informationTableView,
            reviewsHeaderLabel,
            reviewsContainerStackView,
            reviewsEmptyLabel,
            viewAllReviewsButton
        )
        backdropImageView.layer.addSublayer(backdropGradient)
        
        headerStackView.addArrangedSubviews(titleLabel, taglineLabel)
        headerStackView.setCustomSpacing(12, after: taglineLabel)
        headerStackView.addArrangedSubview(metaStackView)
        metaStackView.addArrangedSubviews(ratingBadge, yearBadge, runtimeBadge)
        
        genresScrollView.addSubview(genresContainerView)
        genresContainerView.addSubview(genresStackView)
        
        videosScrollView.addSubview(videosStackView)
        
        // Layout
        backdropImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(230)
        }
        
        posterImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(110)
            make.width.equalTo(130)
            make.height.equalTo(195)
        }
        
        headerStackView.snp.makeConstraints { make in
            make.top.equalTo(posterImageView.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(24)
        }
        
        genresScrollView.snp.makeConstraints { make in
            make.top.equalTo(headerStackView.snp.bottom).offset(14)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(30)
        }
        
        genresContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalToSuperview()
            make.width.greaterThanOrEqualTo(genresScrollView.snp.width)
        }
        
        genresStackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview()
            make.trailing.lessThanOrEqualToSuperview()
        }
        
        // Trailers & Videos Section directly below genres
        videosHeaderLabel.snp.makeConstraints { make in
            make.top.equalTo(genresScrollView.snp.bottom).offset(20)
            make.leading.equalToSuperview().offset(16)
        }
        
        videosScrollView.snp.makeConstraints { make in
            make.top.equalTo(videosHeaderLabel.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(172)
        }
        
        videosStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16))
            make.height.equalToSuperview()
        }
        
        videosEmptyLabel.snp.makeConstraints { make in
            make.top.equalTo(videosHeaderLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        overviewHeaderLabel.snp.makeConstraints { make in
            make.top.equalTo(videosScrollView.snp.bottom).offset(24)
            make.leading.equalToSuperview().offset(16)
        }
        
        overviewTextLabel.snp.makeConstraints { make in
            make.top.equalTo(overviewHeaderLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        detailsHeaderLabel.snp.makeConstraints { make in
            make.top.equalTo(overviewTextLabel.snp.bottom).offset(20)
            make.leading.equalToSuperview().offset(16)
        }
        
        informationTableView.snp.makeConstraints { make in
            make.top.equalTo(detailsHeaderLabel.snp.bottom).offset(8)
            make.horizontalEdges.equalToSuperview().inset(16)
            make.height.equalTo(160)
        }
        
        reviewsHeaderLabel.snp.makeConstraints { make in
            make.top.equalTo(informationTableView.snp.bottom).offset(24)
            make.leading.equalToSuperview().offset(16)
        }
        
        reviewsContainerStackView.snp.makeConstraints { make in
            make.top.equalTo(reviewsHeaderLabel.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview()
        }
        
        reviewsEmptyLabel.snp.makeConstraints { make in
            make.top.equalTo(reviewsHeaderLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        viewAllReviewsButton.snp.makeConstraints { make in
            make.top.equalTo(reviewsContainerStackView.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(44)
            make.bottom.equalToSuperview().offset(-32)
        }
    }
    
    // MARK: - Actions
    @objc private func didPullToRefresh() {
        presenter?.refresh()
    }
    
    @objc private func didTapWatchTrailer() {
        presenter?.didTapWatchTrailer()
    }
    
    @objc private func didTapViewAllReviews() {
        presenter?.didTapViewAllReviews()
    }
    
    @objc private func didTapShare() {
        presenter?.didTapShare()
    }
    
    // MARK: - Navigation Bar Title Update
    func updateNavigationBarTitle() {
        guard let movieTitle = movieTitle, !movieTitle.isEmpty else {
            navigationItem.title = nil
            return
        }
        
        // Convert posterImageView frame to the view's coordinate space
        let posterRectInView = posterImageView.convert(posterImageView.bounds, to: view)
        let navBarBottom = navigationController?.navigationBar.frame.maxY ?? view.safeAreaInsets.top
        let threshold = max(navBarBottom, view.safeAreaInsets.top)
        
        let hasScrolledPastPoster = posterRectInView.maxY <= threshold && posterImageView.frame.height > 0
        
        if hasScrolledPastPoster {
            if navigationItem.title != movieTitle {
                navigationItem.title = movieTitle
            }
        } else {
            if navigationItem.title != nil {
                navigationItem.title = nil
            }
        }
    }
}

// MARK: - MovieDetailViewProtocol
extension MovieDetailViewController: MovieDetailViewProtocol {
    func showLoading() {
        stateView.isHidden = true
        if !refreshControl.isRefreshing {
            activityIndicator.startAnimating()
        }
    }
    
    func hideLoading() {
        activityIndicator.stopAnimating()
        refreshControl.endRefreshing()
    }
    
    func showMovieDetail(_ detail: MovieDetailEntity) {
        stateView.isHidden = true
        self.movieTitle = detail.title
        titleLabel.text = detail.title
        updateNavigationBarTitle()
        taglineLabel.text = detail.tagline
        taglineLabel.isHidden = (detail.tagline?.isEmpty ?? true)
        if taglineLabel.isHidden {
            headerStackView.setCustomSpacing(12, after: titleLabel)
        } else {
            headerStackView.setCustomSpacing(6, after: titleLabel)
            headerStackView.setCustomSpacing(12, after: taglineLabel)
        }
        
        ratingBadge.configure(with: detail.formattedRating)
        yearBadge.text = detail.releaseYear
        runtimeBadge.text = detail.formattedRuntime
        overviewTextLabel.text = detail.overview
        
        backdropImageView.kf.setImage(
            with: detail.backdropURL,
            options: [.transition(.fade(0.3)), .cacheOriginalImage]
        )
        
        posterImageView.kf.setImage(
            with: detail.posterURL,
            options: [.transition(.fade(0.3)), .cacheOriginalImage]
        )
        
        // Populate Genres
        genresStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        detail.genres?.forEach { genre in
            let pill = UILabel()
            pill.text = "  \(genre.name)  "
            pill.font = .systemFont(ofSize: 12, weight: .semibold)
            pill.textColor = .systemRed
            pill.backgroundColor = UIColor.systemRed.withAlphaComponent(0.12)
            pill.layer.cornerRadius = 6
            pill.layer.masksToBounds = true
            genresStackView.addArrangedSubview(pill)
            pill.snp.makeConstraints { make in
                make.height.equalTo(26)
            }
        }
        
        // Populate Information TableView
        informationItems = [
            ("Status", detail.status ?? "Released"),
            ("Release Date", detail.formattedReleaseDate),
            ("Original Language", (detail.originalLanguage ?? "en").uppercased()),
            ("Budget", detail.formattedBudget),
            ("Revenue", detail.formattedRevenue)
        ]
        informationTableView.reloadData()
        informationTableView.snp.updateConstraints { make in
            make.height.equalTo(informationItems.count * 32)
        }
    }
    
    func showVideos(_ videos: [VideoEntity]) {
        videosStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        if videos.isEmpty {
            videosHeaderLabel.text = "Trailers & Videos"
            videosScrollView.isHidden = true
            videosEmptyLabel.isHidden = false
            videosScrollView.snp.updateConstraints { make in
                make.height.equalTo(0)
            }
        } else {
            videosHeaderLabel.text = "Trailers & Videos (\(videos.count))"
            videosScrollView.isHidden = false
            videosEmptyLabel.isHidden = true
            videosScrollView.snp.updateConstraints { make in
                make.height.equalTo(172)
            }
            
            for video in videos {
                let card = VideoCardView(video: video) { [weak self] in
                    self?.presenter?.didTapVideo(video)
                }
                videosStackView.addArrangedSubview(card)
            }
        }
    }
    
    func showTrailer(video: VideoEntity?) {
        showVideos(video != nil ? [video!] : [])
    }
    
    func showReviews(_ reviews: [ReviewEntity], totalResults: Int) {
        reviewsContainerStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        reviewsHeaderLabel.text = "User Reviews (\(totalResults))"
        
        if reviews.isEmpty {
            reviewsEmptyLabel.isHidden = false
            viewAllReviewsButton.isHidden = true
        } else {
            reviewsEmptyLabel.isHidden = true
            // Display first 3 reviews
            let previewReviews = Array(reviews.prefix(3))
            for review in previewReviews {
                let cell = ReviewCardCell()
                let isExpanded = expandedDetailReviewIDs.contains(review.id)
                cell.configure(with: review, isExpanded: isExpanded) { [weak self, weak cell] in
                    guard let self = self, let cell = cell else { return }
                    if self.expandedDetailReviewIDs.contains(review.id) {
                        self.expandedDetailReviewIDs.remove(review.id)
                    } else {
                        self.expandedDetailReviewIDs.insert(review.id)
                    }
                    let isNowExpanded = self.expandedDetailReviewIDs.contains(review.id)
                    UIView.animate(withDuration: 0.25) {
                        cell.setExpanded(isNowExpanded)
                        self.contentView.layoutIfNeeded()
                    }
                }
                reviewsContainerStackView.addArrangedSubview(cell)
            }
            
            viewAllReviewsButton.setTitle("Show All Reviews", for: .normal)
        }
    }
    
    func showError(message: String) {
        stateView.showError(message: message) { [weak self] in
            self?.presenter?.viewDidLoad()
        }
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate (Information TableView)
extension MovieDetailViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return informationItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: InformationRowCell.reuseIdentifier, for: indexPath) as? InformationRowCell else {
            return UITableViewCell()
        }
        let item = informationItems[indexPath.row]
        cell.configure(title: item.title, value: item.value)
        return cell
    }
}

// MARK: - InformationRowCell (Table View without separator & 0 padding)
final class InformationRowCell: UITableViewCell {
    static let reuseIdentifier = "InformationRowCell"
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .label
        label.textAlignment = .right
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubviews(titleLabel, valueLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
        }
        
        valueLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
            make.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(8)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(title: String, value: String) {
        titleLabel.text = title
        valueLabel.text = value
    }
}

// MARK: - UIScrollViewDelegate
extension MovieDetailViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateNavigationBarTitle()
    }
}

// MARK: - VideoCardView
final class VideoCardView: UIView {
    let video: VideoEntity
    private let onTap: () -> Void
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.separator.withAlphaComponent(0.2).cgColor
        return view
    }()
    
    private let thumbnailImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .black
        iv.layer.cornerRadius = 8
        return iv
    }()
    
    private let playOverlay: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        view.layer.cornerRadius = 18
        view.layer.masksToBounds = true
        
        let icon = UIImageView(image: UIImage(systemName: "play.fill"))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        view.addSubview(icon)
        icon.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(16)
        }
        return view
    }()
    
    private let typeBadge: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10, weight: .bold)
        label.textColor = .white
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        return label
    }()
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .label
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    
    init(video: VideoEntity, onTap: @escaping () -> Void) {
        self.video = video
        self.onTap = onTap
        super.init(frame: .zero)
        setupUI()
        configure()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(containerView)
        containerView.addSubviews(thumbnailImageView, titleLabel)
        thumbnailImageView.addSubviews(playOverlay, typeBadge)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(200)
            make.height.equalTo(168)
        }
        
        thumbnailImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(6)
            make.height.equalTo(106)
        }
        
        playOverlay.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(36)
        }
        
        typeBadge.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(6)
            make.bottom.equalToSuperview().offset(-6)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(thumbnailImageView.snp.bottom).offset(6)
            make.leading.trailing.equalToSuperview().inset(8)
            make.bottom.lessThanOrEqualToSuperview().offset(-6)
        }
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTap))
        addGestureRecognizer(tap)
        isUserInteractionEnabled = true
    }
    
    private func configure() {
        titleLabel.text = video.name
        typeBadge.text = "  \(video.type.uppercased())  "
        if video.isTrailer {
            typeBadge.backgroundColor = .systemRed
        } else {
            typeBadge.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        }
        
        thumbnailImageView.kf.setImage(
            with: video.youtubeThumbnailURL,
            options: [.transition(.fade(0.2)), .cacheOriginalImage]
        )
    }
    
    @objc private func didTap() {
        onTap()
    }
}
