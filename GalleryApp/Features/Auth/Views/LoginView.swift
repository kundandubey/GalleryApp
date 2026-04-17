//
//  LoginView.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: AuthViewModel

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Text("Basic Gallery")
                .font(.system(size: 34, weight: .bold, design: .rounded))
            Text("Sign in to explore wallpapers and keep them offline.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button(action: {
                Task { await viewModel.signIn() }
            }) {
                HStack {
                    Image(systemName: "globe")
                    Text(viewModel.isLoading ? "Signing in..." : "Continue with Google")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isLoading)
            .padding(.horizontal)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()
        }
        .padding(.bottom, 40)
    }
}
