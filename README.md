# BasicGalleryApp

A SwiftUI iOS gallery app built with MVVM architecture. Users can sign in with Google, browse paginated wallpapers from an online API, and continue browsing already-loaded images offline.

## Features
- Google Sign-In
- Paginated online wallpaper list
- Offline persistence using SwiftData (stores image metadata + binary image data)
- Profile page with logout
- MVVM architecture + repository pattern + dependency injection

## Tech Stack
- Swift 5.9+
- SwiftUI
- SwiftData
- GoogleSignIn (Swift Package dependency)
- XcodeGen (for generating `.xcodeproj` from `project.yml`)

## Open Image API
This project uses the free Picsum API:
- `https://picsum.photos/v2/list?page={page}&limit={limit}`

## Project Setup
1. Install XcodeGen if not already installed:
   - `brew install xcodegen`
2. From project root, generate the Xcode project:
   - `xcodegen generate`
3. Open the generated project:
   - `open BasicGalleryApp.xcodeproj`

## Google Sign-In Setup
1. Create an iOS OAuth client in Google Cloud Console.
2. Add `GoogleService-Info.plist` to the app target resources.
3. In `GalleryApp/Resources/Info.plist`, replace:
   - `GIDClientID` with your iOS client ID
   - `REVERSED_CLIENT_ID` URL scheme with your reversed client ID

## Build & Run
- Minimum iOS target: 17.0
- Build and run on simulator or real device from Xcode.

## Architecture Overview
- `Core/Models`: Domain models
- `Core/Networking`: API client
- `Core/Persistence`: SwiftData models + container setup
- `Core/Repositories`: Data orchestration (remote + local cache)
- `Core/Services`: Auth and shared app services
- `Features/*`: Feature-specific MVVM modules
- `Shared/Views`: App root/navigation composition

## Dependencies
Third-party library:
- `GoogleSignIn` (`https://github.com/google/GoogleSignIn-iOS`)

## Notes
- Offline mode works for previously loaded images.
- If network fails, the gallery falls back to cached page data stored locally.
