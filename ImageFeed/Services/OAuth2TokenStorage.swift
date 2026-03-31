//
//  OAuth2TokenStorage.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import Foundation

final class OAuth2TokenStorage {

    static let shared = OAuth2TokenStorage()
    private init() {}

    private let tokenKey = "oauth_token"

    var token: String? {
        get { UserDefaults.standard.string(forKey: tokenKey) }
        set { UserDefaults.standard.set(newValue, forKey: tokenKey) }
    }

    func removeToken() {
        UserDefaults.standard.removeObject(forKey: tokenKey)
    }
}
