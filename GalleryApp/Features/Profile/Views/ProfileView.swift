//
//  ProfileView.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import SwiftUI

struct ProfileView: View {
    let profile: UserProfile
    let onLogout: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if let avatarURL = profile.avatarURL {
                    AsyncImage(url: avatarURL) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 88, height: 88)
                    .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 88, height: 88)
                        .overlay {
                            Image(systemName: "person.fill")
                                .foregroundStyle(.secondary)
                        }
                }

                Text(profile.fullName)
                    .font(.title3.weight(.semibold))
                Text(profile.email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button("Logout", role: .destructive, action: onLogout)
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 10)

                Spacer()
            }
            .padding()
            .navigationTitle("Profile")
        }
    }
}
