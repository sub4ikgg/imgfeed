//
//  TabBarController.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import UIKit

final class TabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        setupViewControllers()
    }

    private func setupAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(named: "YP Black") ?? UIColor(red: 26/255, green: 27/255, blue: 34/255, alpha: 1)
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(named: "YP White") ?? .white
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(named: "YP Gray") ?? .lightGray
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
    }

    private func setupViewControllers() {
        let imagesListVC = ImagesListViewController()
        let editorialImage = UIImage(named: "tab_editorial_active")
            ?? UIImage(systemName: "photo.stack")
        imagesListVC.tabBarItem = UITabBarItem(title: nil, image: editorialImage, selectedImage: editorialImage)

        let profileVC = ProfileViewController()
        let profileImage = UIImage(named: "tab_profile_active")
            ?? UIImage(systemName: "person.crop.circle")
        profileVC.tabBarItem = UITabBarItem(title: nil, image: profileImage, selectedImage: profileImage)

        viewControllers = [imagesListVC, profileVC]
    }
}
