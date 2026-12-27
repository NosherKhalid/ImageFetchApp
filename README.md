# ImageFetchApp

An iOS app that fetches and displays images from the Unsplash API, built with SwiftUI and local Swift packages (`CoreKit`, `NetworkKit`, `CacheKit`, `ImageServiceKit`, `ImageListFeature`, `ImageDetailFeature`).

## Requirements
- Xcode 26.2 or later (iOS 26.2 deployment target, Swift tools 6.2)
- A free Unsplash API key: https://unsplash.com/oauth/applications

## Setup
1. Clone the repo.
2. Copy `Secrets.example.swift` to `ImageFetchApp/Secrets.swift` (gitignored) and put your Unsplash **Access Key** in it.
3. Open `ImageFetchApp.xcodeproj`, select your own Team under Signing & Capabilities, and change the bundle identifier if needed.
4. Build and run.
