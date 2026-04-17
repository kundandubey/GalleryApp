//
//  CachedWallpaper.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation
import SwiftData

@Model
final class CachedWallpaper {
    @Attribute(.unique) var remoteID: String
    var author: String
    var remoteURL: String
    var page: Int
    var imageData: Data
    var cachedAt: Date

    init(
        remoteID: String,
        author: String,
        remoteURL: String,
        page: Int,
        imageData: Data,
        cachedAt: Date = .now
    ) {
        self.remoteID = remoteID
        self.author = author
        self.remoteURL = remoteURL
        self.page = page
        self.imageData = imageData
        self.cachedAt = cachedAt
    }
}
