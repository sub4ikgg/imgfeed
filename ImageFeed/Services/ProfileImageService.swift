//
//  ProfileImageService.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import Foundation

final class ProfileImageService {

    static let shared = ProfileImageService()
    static let didChangeNotification = Notification.Name("ProfileImageProviderDidChange")

    private init() {}

    private(set) var avatarURL: String?
    private var task: URLSessionTask?
    private let urlSession = URLSession.shared

    func fetchProfileImageURL(username: String, _ completion: @escaping (Result<String, Error>) -> Void) {
        assert(Thread.isMainThread)
        task?.cancel()

        guard let request = makeProfileImageRequest(username: username) else {
            completion(.failure(NetworkError.urlSessionError))
            return
        }

        task = urlSession.objectTask(for: request) { [weak self] (result: Result<UserResult, Error>) in
            guard let self else { return }
            switch result {
            case .success(let userResult):
                let avatarURL = userResult.profileImage?.medium ?? userResult.profileImage?.small ?? ""
                self.avatarURL = avatarURL
                NotificationCenter.default.post(
                    name: ProfileImageService.didChangeNotification,
                    object: self,
                    userInfo: ["URL": avatarURL]
                )
                completion(.success(avatarURL))
            case .failure(let error):
                completion(.failure(error))
            }
            self.task = nil
        }
        task?.resume()
    }

    func clearAvatarURL() {
        avatarURL = nil
    }

    private func makeProfileImageRequest(username: String) -> URLRequest? {
        guard let token = OAuth2TokenStorage.shared.token else { return nil }
        guard let url = URL(string: "https://api.unsplash.com/users/\(username)") else { return nil }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }
}
