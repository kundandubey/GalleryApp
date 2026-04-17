//
//  Wallpaper.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation

struct Wallpaper: Identifiable, Hashable {
    let id: String
    let author: String
    let remoteURL: URL
    let imageData: Data?
}

struct WallpaperDTO: Decodable {
    let id: String
    let author: String
    let downloadURL: String

    enum CodingKeys: String, CodingKey {
        case id
        case author
        case downloadURL = "download_url"
    }
}
