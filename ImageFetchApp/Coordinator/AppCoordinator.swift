//
//  AppCoordinator.swift
//  ImageFetchApp
//
//  Created by Nosher Khalid on 1/31/26.
//

import Foundation
import SwiftUI
import CoreKit
import NetworkKit
import CacheKit
import ImageServiceKit
import ImageListFeature

@MainActor
@Observable
class AppCoordinator {
    
    private let imageService: ImageServiceImpl
    
    init() {
        // Setup dependencies
        let baseURL = URL(string: "https://api.unsplash.com")!
        let networkClient = NetworkClientImpl(baseURL: baseURL)
        
        // Setup cache directory
        let cacheDirectory = FileManager.default.urls(
            for: .cachesDirectory,
            in: .userDomainMask
        ).first!.appendingPathComponent("ImageCache")
        
        let imageCache = try! ImageCache(diskCacheDirectory: cacheDirectory)
        
        // Unsplash API key (see Secrets.example.swift)
        let clientId = Secrets.unsplashClientID
        
        self.imageService = ImageServiceImpl(
            networkClient: networkClient,
            imageCache: imageCache,
            clientId: clientId
        )
        
        print("✅ AppCoordinator initialized")
    }
    
    func start() -> some View {
        print("✅ AppCoordinator.start() called")
        let coordinator = ImageListCoordinator(imageService: imageService)
        return coordinator.start()
    }
}
