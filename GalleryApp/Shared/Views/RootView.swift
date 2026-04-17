//
//  RootView.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var modelContext

    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var galleryViewModelHolder = GalleryViewModelHolder()

    var body: some View {
        Group {
            if authViewModel.isAuthenticated,
               let profile = authViewModel.userProfile,
               let galleryViewModel = galleryViewModelHolder.viewModel {
                TabView {
                    GalleryView(viewModel: galleryViewModel)
                        .tabItem {
                            Label("Gallery", systemImage: "photo.on.rectangle")
                        }

                    ProfileView(profile: profile) {
                        authViewModel.signOut()
                    }
                    .tabItem {
                        Label("Profile", systemImage: "person.crop.circle")
                    }
                }
            } else {
                LoginView(viewModel: authViewModel)
            }
        }
        .task {
            if galleryViewModelHolder.viewModel == nil {
                let repository = WallpaperRepository(modelContext: modelContext)
                galleryViewModelHolder.viewModel = GalleryViewModel(repository: repository)
            }

            if !authViewModel.isAuthenticated {
                await authViewModel.restoreSession()
            }
        }
    }
}

@MainActor
final class GalleryViewModelHolder: ObservableObject {
    @Published var viewModel: GalleryViewModel?
}
