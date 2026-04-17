//
//  AuthViewModel.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation

@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var isAuthenticated = false
    @Published private(set) var userProfile: UserProfile?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private let authService: AuthServicing

    init(authService: AuthServicing = GoogleAuthService()) {
        self.authService = authService
    }

    func restoreSession() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        if let profile = await authService.restorePreviousSignIn() {
            userProfile = profile
            isAuthenticated = true
        }
    }

    func signIn() async {
        guard !isLoading else { return }
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let profile = try await authService.signIn()
            userProfile = profile
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
            isAuthenticated = false
        }
    }

    func signOut() {
        authService.signOut()
        userProfile = nil
        isAuthenticated = false
    }
}
