//
//  ProfileService.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import Foundation

final class ProfileService {

    static let shared = ProfileService()
    private init() {}

    private(set) var profile: Profile?
    private var task: URLSessionTask?
    private let urlSession = URLSession.shared

    func fetchProfile(_ token: String, completion: @escaping (Result<Profile, Error>) -> Void) {
        assert(Thread.isMainThread)
        task?.cancel()

        guard let request = makeProfileRequest(token: token) else {
            completion(.failure(NetworkError.urlSessionError))
            return
        }

        task = urlSession.objectTask(for: request) { [weak self] (result: Result<UserResult, Error>) in
            guard let self else { return }
            switch result {
            case .success(let userResult):
                let profile = Profile(result: userResult)
                self.profile = profile
                completion(.success(profile))
            case .failure(let error):
                completion(.failure(error))
            }
            self.task = nil
        }
        task?.resume()
    }

    func clearProfile() {
        profile = nil
    }

    private func makeProfileRequest(token: String) -> URLRequest? {
        guard let url = URL(string: "https://api.unsplash.com/me") else { return nil }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }
}
