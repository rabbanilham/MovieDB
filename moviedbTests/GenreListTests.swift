//
//  GenreListTests.swift
//  moviedbTests
//
//  Created by Bagas on 27/11/26.
//

import XCTest
@testable import moviedb

final class GenreListTests: XCTestCase {
    
    // MARK: - Mocks
    private final class MockView: GenreListViewProtocol {
        var presenter: GenreListPresenterProtocol?
        var didCallShowLoading = false
        var didCallHideLoading = false
        var receivedGenres: [GenreEntity]?
        var receivedError: String?
        
        func showLoading() { didCallShowLoading = true }
        func hideLoading() { didCallHideLoading = true }
        func showGenres(_ genres: [GenreEntity]) { receivedGenres = genres }
        func showError(message: String) { receivedError = message }
    }
    
    private final class MockRouter: GenreListRouterProtocol {
        var navigatedGenre: GenreEntity?
        
        static func createModule() -> UIViewController { UIViewController() }
        func navigateToDiscover(genre: GenreEntity) { navigatedGenre = genre }
    }
    
    private final class MockInteractor: GenreListInteractorInputProtocol {
        weak var presenter: GenreListInteractorOutputProtocol?
        var shouldFail = false
        
        func fetchGenres() async {
            if shouldFail {
                presenter?.didFail(with: ServiceErrors.networkError("Failed"))
            } else {
                presenter?.didFetchGenres([
                    GenreEntity(id: 28, name: "Action"),
                    GenreEntity(id: 12, name: "Adventure")
                ])
            }
        }
    }
    
    // MARK: - Tests
    func testPresenterSuccessFlow() async {
        let view = MockView()
        let interactor = MockInteractor()
        let router = MockRouter()
        let presenter = GenreListPresenter()
        
        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter
        
        presenter.viewDidLoad()
        XCTAssertTrue(view.didCallShowLoading)
        
        // Let async interactor complete
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        XCTAssertTrue(view.didCallHideLoading)
        XCTAssertEqual(presenter.genres.count, 2)
        XCTAssertEqual(view.receivedGenres?.first?.name, "Action")
        
        // Test selection navigation
        presenter.didSelectGenre(at: 1)
        XCTAssertEqual(router.navigatedGenre?.id, 12)
    }
    
    func testPresenterFailureFlow() async {
        let view = MockView()
        let interactor = MockInteractor()
        interactor.shouldFail = true
        let presenter = GenreListPresenter()
        
        presenter.view = view
        presenter.interactor = interactor
        interactor.presenter = presenter
        
        presenter.viewDidLoad()
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        XCTAssertTrue(view.didCallHideLoading)
        XCTAssertNotNil(view.receivedError)
        XCTAssertEqual(presenter.genres.count, 0)
    }
    
    func testInteractorWithMockNetwork() async {
        let mockNetwork = MockNetworkManager()
        mockNetwork.resultToReturn = GenreResponse(genres: [GenreEntity(id: 35, name: "Comedy")])
        
        let interactor = GenreListInteractor(networkManager: mockNetwork)
        
        final class OutputSpy: GenreListInteractorOutputProtocol {
            var fetched: [GenreEntity]?
            var failed: Error?
            func didFetchGenres(_ genres: [GenreEntity]) { fetched = genres }
            func didFail(with error: Error) { failed = error }
        }
        
        let output = OutputSpy()
        interactor.presenter = output
        
        await interactor.fetchGenres()
        try? await Task.sleep(nanoseconds: 50_000_000)
        
        XCTAssertEqual(output.fetched?.count, 1)
        XCTAssertEqual(output.fetched?.first?.name, "Comedy")
    }
    
    @MainActor
    func testGenreListViewControllerTableView() {
        let vc = GenreListViewController()
        _ = vc.view
        
        let genres = [
            GenreEntity(id: 28, name: "Action"),
            GenreEntity(id: 12, name: "Adventure")
        ]
        
        final class PresenterMock: GenreListPresenterProtocol {
            var view: GenreListViewProtocol?
            var interactor: GenreListInteractorInputProtocol?
            var router: GenreListRouterProtocol?
            var genres: [GenreEntity] = []
            var selectedIndex: Int?
            
            func viewDidLoad() {}
            func refresh() {}
            func didSelectGenre(at index: Int) { selectedIndex = index }
        }
        
        let presenter = PresenterMock()
        presenter.genres = genres
        vc.presenter = presenter
        
        vc.showGenres(genres)
        
        XCTAssertEqual(vc.tableView(UITableView(), numberOfRowsInSection: 0), 2)
    }
}
