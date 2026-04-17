//
//  PicsumAPI.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation

protocol WallpaperAPIClient {
    func fetchWallpapers(page: Int, limit: Int) async throws -> [WallpaperDTO]
}

struct PicsumAPI: WallpaperAPIClient {
    private let baseURL = URL(string: "https://picsum.photos/v2/list")!
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchWallpapers(page: Int, limit: Int) async throws -> [WallpaperDTO] {
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "limit", value: String(limit))
        ]

        guard let url = components?.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await session.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode([WallpaperDTO].self, from: data)
    }
}
