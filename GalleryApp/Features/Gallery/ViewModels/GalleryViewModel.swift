//
//  GalleryViewModel.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation

@MainActor
final class GalleryViewModel: ObservableObject {
    @Published private(set) var wallpapers: [Wallpaper] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isRefreshing = false
    @Published var errorMessage: String?

    private let repository: WallpaperRepositoryType
    private(set) var currentPage = 1
    private let pageSize = 20
    private var hasMore = true

    init(repository: WallpaperRepositoryType) {
        self.repository = repository
    }

    func loadInitial() async {
        guard wallpapers.isEmpty else { return }
        await fetchPage(reset: true)
    }

    func refresh() async {
        await fetchPage(reset: true, isUserRefresh: true)
    }

    func loadMoreIfNeeded(currentItem: Wallpaper) async {
        guard hasMore, !isLoading else { return }
        let thresholdIndex = wallpapers.index(wallpapers.endIndex, offsetBy: -5, limitedBy: wallpapers.startIndex) ?? wallpapers.startIndex
        if let currentIndex = wallpapers.firstIndex(of: currentItem), currentIndex >= thresholdIndex {
            await fetchPage(reset: false)
        }
    }

    private func fetchPage(reset: Bool, isUserRefresh: Bool = false) async {
        if reset {
            currentPage = 1
            hasMore = true
            if isUserRefresh {
                isRefreshing = true
            }
        }

        guard hasMore else {
            isRefreshing = false
            return
        }

        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            isRefreshing = false
        }

        do {
            let fetched = try await repository.fetchWallpapers(page: currentPage, limit: pageSize)
            if reset {
                wallpapers = fetched
            } else {
                wallpapers.append(contentsOf: fetched)
            }

            hasMore = fetched.count == pageSize
            if hasMore {
                currentPage += 1
            }
        } catch {
            if reset {
                wallpapers = []
            }
            errorMessage = "Could not load wallpapers. Connect to the internet at least once to populate offline cache."
        }
    }
}
