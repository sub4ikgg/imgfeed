//
//  SingleImageViewController.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import UIKit
import Kingfisher

final class SingleImageViewController: UIViewController {

    // MARK: - Public Properties

    var imageURL: URL?

    // MARK: - Private Properties

    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.minimumZoomScale = 0.1
        scrollView.maximumZoomScale = 1.25
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = true
        return imageView
    }()

    private let backButton: UIButton = {
        let button = UIButton(type: .custom)
        let image = UIImage(named: "nav_back_button_white")
        button.setImage(image, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let shareButton: UIButton = {
        let button = UIButton(type: .custom)
        if let named = UIImage(named: "share_button") {
            button.setImage(named, for: .normal)
        } else {
            button.backgroundColor = UIColor(white: 0.1, alpha: 0.85)
            button.layer.cornerRadius = 25
            button.clipsToBounds = true
            let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
            let symbol = UIImage(systemName: "square.and.arrow.up", withConfiguration: config)
            button.setImage(symbol?.withTintColor(.white, renderingMode: .alwaysOriginal), for: .normal)
        }
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    // MARK: - Lifecycle

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupGestures()
        loadImage()
    }

    // MARK: - Private Methods

    private func setupUI() {
        view.backgroundColor = UIColor(named: "YP Black") ?? UIColor(red: 26/255, green: 27/255, blue: 34/255, alpha: 1)

        view.addSubview(scrollView)
        scrollView.addSubview(imageView)
        view.addSubview(backButton)
        view.addSubview(shareButton)

        scrollView.delegate = self

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            shareButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            shareButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            shareButton.widthAnchor.constraint(equalToConstant: 50),
            shareButton.heightAnchor.constraint(equalToConstant: 50)
        ])

        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        shareButton.addTarget(self, action: #selector(shareButtonTapped), for: .touchUpInside)
    }

    private func setupGestures() {
        let doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTapGesture.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTapGesture)
    }

    private func loadImage() {
        guard let url = imageURL else { return }
        UIBlockingProgressHUD.show()
        imageView.kf.setImage(with: url, placeholder: UIImage(named: "photo_stub")) { [weak self] result in
            UIBlockingProgressHUD.dismiss()
            guard let self else { return }
            switch result {
            case .success(let imageResult):
                self.rescaleAndCenterImageInScrollView(image: imageResult.image)
            case .failure:
                self.showError()
            }
        }
    }

    private func rescaleAndCenterImageInScrollView(image: UIImage) {
        view.layoutIfNeeded()
        let visibleRectSize = scrollView.bounds.size
        let imageSize = image.size
        guard imageSize.width > 0, imageSize.height > 0 else { return }
        let hScale = visibleRectSize.width / imageSize.width
        let vScale = visibleRectSize.height / imageSize.height
        let fillScale = max(hScale, vScale)
        let fitScale = min(hScale, vScale)
        scrollView.minimumZoomScale = fitScale
        scrollView.maximumZoomScale = fillScale * 3
        scrollView.setZoomScale(fillScale, animated: false)
        scrollView.layoutIfNeeded()
        imageView.frame = CGRect(origin: .zero, size: CGSize(width: imageSize.width * fillScale, height: imageSize.height * fillScale))
        scrollView.contentSize = imageView.frame.size
        centerImage()
    }

    private func centerImage() {
        let scrollViewSize = scrollView.bounds.size
        let imageSize = imageView.frame.size
        let hInset = max(0, (scrollViewSize.width - imageSize.width) / 2)
        let vInset = max(0, (scrollViewSize.height - imageSize.height) / 2)
        scrollView.contentInset = UIEdgeInsets(top: vInset, left: hInset, bottom: vInset, right: hInset)
    }

    private func showError() {
        let alert = UIAlertController(
            title: "Что-то пошло не так(",
            message: "Попробовать ещё раз?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Не надо", style: .cancel))
        alert.addAction(UIAlertAction(title: "Повторить", style: .default) { [weak self] _ in
            self?.loadImage()
        })
        present(alert, animated: true)
    }

    @objc private func backButtonTapped() {
        dismiss(animated: true)
    }

    @objc private func shareButtonTapped() {
        guard let image = imageView.image else { return }
        let activityVC = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        present(activityVC, animated: true)
    }

    @objc private func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
        let fillScale = scrollView.maximumZoomScale / 3
        if scrollView.zoomScale < scrollView.maximumZoomScale / 1.5 {
            let location = recognizer.location(in: imageView)
            let zoomRect = CGRect(
                x: location.x - 25,
                y: location.y - 25,
                width: 50,
                height: 50
            )
            scrollView.zoom(to: zoomRect, animated: true)
        } else {
            scrollView.setZoomScale(fillScale, animated: true)
        }
    }
}

// MARK: - UIScrollViewDelegate

extension SingleImageViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerImage()
    }
}
