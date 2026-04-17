//
//  BasicGalleryApp.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 16/04/26.
//

import SwiftData
import SwiftUI

@main
struct BasicGalleryApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(PersistenceController.sharedContainer)
    }
}
