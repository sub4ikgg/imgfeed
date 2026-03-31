//
//  Photo.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import Foundation

struct Photo {
    let id: String
    let size: CGSize
    let createdAt: Date?
    let welcomeDescription: String?
    let thumbImageURL: String
    let largeImageURL: String
    var isLiked: Bool
}

struct PhotoResult: Decodable {
    let id: String
    let width: Int
    let height: Int
    let createdAt: String?
    let description: String?
    let urls: UrlsResult
    let likedByUser: Bool

    enum CodingKeys: String, CodingKey {
        case id, width, height, description, urls
        case createdAt = "created_at"
        case likedByUser = "liked_by_user"
    }
}

struct UrlsResult: Decodable {
    let full: String
    let thumb: String
}

struct LikePhotoResult: Decodable {
    let photo: LikedPhoto

    struct LikedPhoto: Decodable {
        let id: String
        let likedByUser: Bool

        enum CodingKeys: String, CodingKey {
            case id
            case likedByUser = "liked_by_user"
        }
    }
}
