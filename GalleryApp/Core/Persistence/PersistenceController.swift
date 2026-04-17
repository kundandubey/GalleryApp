//
//  PersistenceController.swift
//  BasicGalleryApp
//
//  Created by kundan dubey on 17/04/26.
//

import Foundation
import SwiftData

enum PersistenceController {
    static let sharedContainer: ModelContainer = {
        let schema = Schema([CachedWallpaper.self])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}
