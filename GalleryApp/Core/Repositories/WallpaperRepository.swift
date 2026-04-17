//
//  WallpaperRepository.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation
import SwiftData

protocol WallpaperRepositoryType {
    func fetchWallpapers(page: Int, limit: Int) async throws -> [Wallpaper]
}

@MainActor
struct WallpaperRepository: WallpaperRepositoryType {
    private let apiClient: WallpaperAPIClient
    private let imageDownloader: ImageDownloading
    private let modelContext: ModelContext

    init(
        apiClient: WallpaperAPIClient = PicsumAPI(),
        imageDownloader: ImageDownloading = ImageCacheService(),
        modelContext: ModelContext
    ) {
        self.apiClient = apiClient
        self.imageDownloader = imageDownloader
        self.modelContext = modelContext
    }

    func fetchWallpapers(page: Int, limit: Int) async throws -> [Wallpaper] {
        do {
            let dtos = try await apiClient.fetchWallpapers(page: page, limit: limit)
            let wallpapers = try await cacheRemoteWallpapers(dtos: dtos, page: page)
            return wallpapers
        } catch {
            let cached = try fetchCachedWallpapers(page: page, limit: limit)
            if cached.isEmpty {
                throw error
            }
            return cached
        }
    }

    private func cacheRemoteWallpapers(dtos: [WallpaperDTO], page: Int) async throws -> [Wallpaper] {
        var wallpapers: [Wallpaper] = []
        wallpapers.reserveCapacity(dtos.count)

        for dto in dtos {
            // Use a constrained size endpoint so offline storage remains practical.
            guard let remoteURL = URL(string: "https://picsum.photos/id/\(dto.id)/600/900") else {
                continue
            }

            let imageData = try await imageDownloader.downloadImageData(from: remoteURL)
            try upsertCachedWallpaper(
                remoteID: dto.id,
                author: dto.author,
                remoteURL: remoteURL.absoluteString,
                page: page,
                imageData: imageData
            )

            wallpapers.append(
                Wallpaper(
                    id: dto.id,
                    author: dto.author,
                    remoteURL: remoteURL,
                    imageData: imageData
                )
            )
        }

        try modelContext.save()
        return wallpapers
    }

    private func upsertCachedWallpaper(
        remoteID: String,
        author: String,
        remoteURL: String,
        page: Int,
        imageData: Data
    ) throws {
        let descriptor = FetchDescriptor<CachedWallpaper>(
            predicate: #Predicate { $0.remoteID == remoteID }
        )

        if let existing = try modelContext.fetch(descriptor).first {
            existing.author = author
            existing.remoteURL = remoteURL
            existing.page = page
            existing.imageData = imageData
            existing.cachedAt = .now
        } else {
            let cachedEntity = CachedWallpaper(
                remoteID: remoteID,
                author: author,
                remoteURL: remoteURL,
                page: page,
                imageData: imageData
            )
            modelContext.insert(cachedEntity)
        }
    }

    private func fetchCachedWallpapers(page: Int, limit: Int) throws -> [Wallpaper] {
        let descriptor = FetchDescriptor<CachedWallpaper>(
            predicate: #Predicate { $0.page == page },
            sortBy: [SortDescriptor(\CachedWallpaper.cachedAt, order: .forward)]
        )

        let entities = try modelContext.fetch(descriptor)
        return entities.prefix(limit).compactMap { entity in
            guard let url = URL(string: entity.remoteURL) else {
                return nil
            }

            return Wallpaper(
                id: entity.remoteID,
                author: entity.author,
                remoteURL: url,
                imageData: entity.imageData
            )
        }
    }
}
