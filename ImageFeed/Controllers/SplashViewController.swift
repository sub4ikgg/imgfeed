//
//  SplashViewController.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import UIKit

final class SplashViewController: UIViewController {

    // MARK: - Private Properties

    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "launch_logo")
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let storage = OAuth2TokenStorage.shared

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        checkToken()
    }

    // MARK: - Private Methods

    private func setupUI() {
        view.backgroundColor = UIColor(named: "YP Black") ?? UIColor(red: 26/255, green: 27/255, blue: 34/255, alpha: 1)
        view.addSubview(logoImageView)
        NSLayoutConstraint.activate([
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 75),
            logoImageView.heightAnchor.constraint(equalToConstant: 78)
        ])
    }

    private func checkToken() {
        if let token = storage.token, !token.isEmpty {
            fetchProfile(token)
        } else {
            showAuthViewController()
        }
    }

    private func showAuthViewController() {
        let authVC = AuthViewController()
        authVC.delegate = self
        let navController = UINavigationController(rootViewController: authVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
    }

    private func switchToTabBarController() {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) else {
            assertionFailure("Invalid window configuration")
            return
        }
        let tabBarController = TabBarController()
        window.rootViewController = tabBarController
        UIView.transition(
            with: window,
            duration: 0.3,
            options: .transitionCrossDissolve,
            animations: nil,
            completion: nil
        )
    }

    private func fetchProfile(_ token: String) {
        UIBlockingProgressHUD.show()
        ProfileService.shared.fetchProfile(token) { [weak self] result in
            UIBlockingProgressHUD.dismiss()
            guard let self else { return }
            switch result {
            case .success(let profile):
                ProfileImageService.shared.fetchProfileImageURL(username: profile.username) { _ in }
                self.switchToTabBarController()
            case .failure:
                self.showAuthError()
            }
        }
    }

    private func showAuthError() {
        OAuth2TokenStorage.shared.removeToken()
        let authVC = AuthViewController()
        authVC.delegate = self
        let navController = UINavigationController(rootViewController: authVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true) { [weak navController] in
            let alert = UIAlertController(
                title: "Что-то пошло не так(",
                message: "Не удалось войти в систему",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            navController?.present(alert, animated: true)
        }
    }
}

// MARK: - AuthViewControllerDelegate

extension SplashViewController: AuthViewControllerDelegate {
    func authViewController(_ vc: AuthViewController, didAuthenticateWithCode code: String) {
        dismiss(animated: true) { [weak self] in
            guard let self else { return }
            UIBlockingProgressHUD.show()
            OAuth2Service.shared.fetchOAuthToken(code: code) { [weak self] result in
                UIBlockingProgressHUD.dismiss()
                guard let self else { return }
                switch result {
                case .success(let token):
                    self.fetchProfile(token)
                case .failure:
                    self.showAuthError()
                }
            }
        }
    }
}
