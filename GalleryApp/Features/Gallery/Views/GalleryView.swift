//
//  GalleryView.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import SwiftUI

struct GalleryView: View {
    @ObservedObject var viewModel: GalleryViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.wallpapers.isEmpty && viewModel.isLoading {
                    ProgressView("Loading wallpapers...")
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(viewModel.wallpapers) { wallpaper in
                                WallpaperCardView(wallpaper: wallpaper)
                                    .onAppear {
                                        Task {
                                            await viewModel.loadMoreIfNeeded(currentItem: wallpaper)
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 12)

                        if viewModel.isLoading {
                            ProgressView()
                                .padding(.vertical)
                        }
                    }
                    .refreshable {
                        await viewModel.refresh()
                    }
                }
            }
            .navigationTitle("Wallpapers")
            .task {
                await viewModel.loadInitial()
            }
            .alert("Error", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { _ in viewModel.errorMessage = nil }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error")
            }
        }
    }
}
