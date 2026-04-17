//
//  ImageCacheService.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation

protocol ImageDownloading {
    func downloadImageData(from url: URL) async throws -> Data
}

struct ImageCacheService: ImageDownloading {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func downloadImageData(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return data
    }
}
