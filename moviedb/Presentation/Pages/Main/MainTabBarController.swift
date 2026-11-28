//
//  MainTabBarController.swift
//  moviedb
//
//  Created by Bagas on 27/11/26.
//

import UIKit

final class MainTabBarController: UITabBarController {
    
    private let genresNavigationController: UINavigationController = {
        let rootVC = GenreListRouter.createModule()
        let nav = UINavigationController(rootViewController: rootVC)
        nav.tabBarItem = UITabBarItem(
            title: "Genres",
            image: UIImage(systemName: "square.grid.2x2"),
            selectedImage: UIImage(systemName: "square.grid.2x2.fill")
        )
        return nav
    }()
    
    private let searchNavigationController: UINavigationController = {
        let rootVC = SearchRouter.createModule()
        let nav = UINavigationController(rootViewController: rootVC)
        nav.tabBarItem = UITabBarItem(
            title: "Search",
            image: UIImage(systemName: "magnifyingglass"),
            selectedImage: UIImage(systemName: "magnifyingglass")
        )
        return nav
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
    }
    
    private func setupTabBar() {
        tabBar.tintColor = .systemRed
        viewControllers = [genresNavigationController, searchNavigationController]
    }
}
