//
//  UIBlockingProgressHUD.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import UIKit

final class UIBlockingProgressHUD {

    private static var window: UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    private static let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        return indicator
    }()

    private static let overlayView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        return view
    }()

    static func show() {
        guard let window = window else { return }
        overlayView.frame = window.bounds
        activityIndicator.center = CGPoint(x: window.bounds.midX, y: window.bounds.midY)
        overlayView.addSubview(activityIndicator)
        window.addSubview(overlayView)
        activityIndicator.startAnimating()
        window.isUserInteractionEnabled = false
    }

    static func dismiss() {
        activityIndicator.stopAnimating()
        overlayView.removeFromSuperview()
        window?.isUserInteractionEnabled = true
    }
}
