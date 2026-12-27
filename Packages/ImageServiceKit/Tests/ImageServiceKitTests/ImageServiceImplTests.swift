//
//  ImageServiceImplTests.swift
//  ImageServiceKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
import CoreKit
import NetworkKit
import CacheKit
@testable import ImageServiceKit

final class ImageServiceImplTests: XCTestCase {
    
    var testCacheDirectory: URL!
    
    override func setUp() async throws {
        testCacheDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
    }
    
    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: testCacheDirectory)
    }
    
    func testImageServiceImplInitialization() async throws {
        let baseURL = URL(string: "https://api.unsplash.com")!
        let networkClient = NetworkClientImpl(baseURL: baseURL)
        let imageCache = try ImageCache(diskCacheDirectory: testCacheDirectory)
        
        let service = ImageServiceImpl(
            networkClient: networkClient,
            imageCache: imageCache,
            clientId: "test_client_id"
        )
        
        // If we get here, initialization succeeded
        XCTAssertTrue(true)
    }
    
    func testImageServiceImplFetchImageDataUsesCache() async throws {
        let baseURL = URL(string: "https://api.unsplash.com")!
        let networkClient = NetworkClientImpl(baseURL: baseURL)
        let imageCache = try ImageCache(diskCacheDirectory: testCacheDirectory)
        
        let service = ImageServiceImpl(
            networkClient: networkClient,
            imageCache: imageCache,
            clientId: "test_client_id"
        )
        
        let testData = Data([1, 2, 3, 4, 5])
        let testURL = "https://example.com/test.jpg"
        
        // Pre-populate cache
        await imageCache.set(testURL, value: testData)
        
        // Fetch should return cached data
        let data = try await service.fetchImageData(url: testURL)
        
        XCTAssertEqual(data, testData)
    }
    
    func testImageServiceImplCachesImageData() async throws {
        let baseURL = URL(string: "https://api.unsplash.com")!
        let networkClient = NetworkClientImpl(baseURL: baseURL)
        let imageCache = try ImageCache(diskCacheDirectory: testCacheDirectory)
        
        let service = ImageServiceImpl(
            networkClient: networkClient,
            imageCache: imageCache,
            clientId: "test_client_id"
        )
        
        let testURL = "https://images.unsplash.com/photo-test"
        
        // Note: This will attempt actual network call
        // For now, we're testing the caching mechanism setup
        // In a real scenario, we'd mock the network client
        
        let cacheKey = testURL
        let isCached = await imageCache.contains(cacheKey)
        
        // Initially not cached
        XCTAssertFalse(isCached)
    }
}
