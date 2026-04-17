//
//  GoogleAuthService.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation
import GoogleSignIn
import UIKit

enum AuthError: LocalizedError {
    case missingClientID
    case missingPresentingViewController
    case missingUserData

    var errorDescription: String? {
        switch self {
        case .missingClientID:
            return "Google client ID was not found in Info.plist."
        case .missingPresentingViewController:
            return "Unable to access the active window to present Google Sign-In."
        case .missingUserData:
            return "Google account information is incomplete."
        }
    }
}

protocol AuthServicing {
    func restorePreviousSignIn() async -> UserProfile?
    func signIn() async throws -> UserProfile
    func signOut()
}

struct GoogleAuthService: AuthServicing {
    func restorePreviousSignIn() async -> UserProfile? {
        do {
            let user = try await GIDSignIn.sharedInstance.restorePreviousSignIn()
            return mapProfile(user: user)
        } catch {
            return nil
        }
    }

    func signIn() async throws -> UserProfile {
        guard let clientID = Bundle.main.object(forInfoDictionaryKey: "GIDClientID") as? String,
              !clientID.isEmpty,
              !clientID.contains("YOUR_IOS_CLIENT_ID") else {
            throw AuthError.missingClientID
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        guard let rootViewController = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?
            .rootViewController else {
            throw AuthError.missingPresentingViewController
        }

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)
        return try profileFromGoogleUser(result.user)
    }

    func signOut() {
        GIDSignIn.sharedInstance.signOut()
    }

    private func profileFromGoogleUser(_ user: GIDGoogleUser) throws -> UserProfile {
        guard let profile = mapProfile(user: user) else {
            throw AuthError.missingUserData
        }
        return profile
    }

    private func mapProfile(user: GIDGoogleUser) -> UserProfile? {
        guard let fullName = user.profile?.name,
              let email = user.profile?.email else {
            return nil
        }
        return UserProfile(
            fullName: fullName,
            email: email,
            avatarURL: user.profile?.imageURL(withDimension: 120)
        )
    }
}
