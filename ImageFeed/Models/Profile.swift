//
//  Profile.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import Foundation

struct Profile {
    let username: String
    let name: String
    let loginName: String
    let bio: String?

    init(result: UserResult) {
        self.username = result.username
        self.name = result.name
        self.loginName = "@\(result.username)"
        self.bio = result.bio
    }
}
