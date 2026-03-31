//
//  WKWebViewCookiesCleaner.swift
//  ImageFeed
//
//  Created by Kirill Efremov on 30.03.2026.
//

import WebKit

final class WKWebViewCookiesCleaner {
    static func clean() {
        WKWebsiteDataStore.default().fetchDataRecords(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes()) { records in
            records.forEach { record in
                WKWebsiteDataStore.default().removeData(
                    ofTypes: record.dataTypes,
                    for: [record],
                    completionHandler: {}
                )
            }
        }
    }
}
