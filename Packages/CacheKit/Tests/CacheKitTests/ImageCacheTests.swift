//
//  ImageCacheTests.swift
//  CacheKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
@testable import CacheKit

final class ImageCacheTests: XCTestCase {
    
    var testDirectory: URL!
    
    override func setUp() async throws {
        testDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
    }
    
    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: testDirectory)
    }
    
    func testImageCacheStoresInBothLayers() async throws {
        let cache = try ImageCache(diskCacheDirectory: testDirectory)
        let testData = "Image Data".data(using: .utf8)!
        
        await cache.set("image_key", value: testData)
        
        // Should be retrievable
        let retrieved = await cache.get("image_key")
        XCTAssertEqual(retrieved, testData)
    }
    
    func testImageCacheRetrievesFromMemoryFirst() async throws {
        let cache = try ImageCache(diskCacheDirectory: testDirectory)
        let testData = Data([1, 2, 3])
        
        // Store in cache
        await cache.set("key", value: testData)
        
        // Remove from disk only (simulating memory hit)
        await cache.removeFromDiskOnly("key")
        
        // Should still retrieve from memory
        let retrieved = await cache.get("key")
        XCTAssertEqual(retrieved, testData)
    }
    
    func testImageCacheFallsBackToDisk() async throws {
        let cache = try ImageCache(diskCacheDirectory: testDirectory)
        let testData = Data([1, 2, 3])
        
        // Store in cache
        await cache.set("key", value: testData)
        
        // Clear memory only
        await cache.clearMemory()
        
        // Should retrieve from disk and repopulate memory
        let retrieved = await cache.get("key")
        XCTAssertEqual(retrieved, testData)
    }
    
    func testImageCacheRemovesFromBothLayers() async throws {
        let cache = try ImageCache(diskCacheDirectory: testDirectory)
        let testData = Data([1, 2, 3])
        
        await cache.set("key", value: testData)
        await cache.remove("key")
        
        let retrieved = await cache.get("key")
        XCTAssertNil(retrieved)
    }
    
    func testImageCacheClearMemoryKeepsDisk() async throws {
        let cache = try ImageCache(diskCacheDirectory: testDirectory)
        let testData = Data([1, 2, 3])
        
        await cache.set("key", value: testData)
        await cache.clearMemory()
        
        // Should still be in disk cache
        let retrieved = await cache.get("key")
        XCTAssertEqual(retrieved, testData)
    }
    
    func testImageCacheRemoveAllClearsBothLayers() async throws {
        let cache = try ImageCache(diskCacheDirectory: testDirectory)
        
        await cache.set("key1", value: Data([1]))
        await cache.set("key2", value: Data([2]))
        await cache.set("key3", value: Data([3]))
        
        await cache.removeAll()
        
        let retrieved1 = await cache.get("key1")
        let retrieved2 = await cache.get("key2")
        let retrieved3 = await cache.get("key3")
        
        XCTAssertNil(retrieved1)
        XCTAssertNil(retrieved2)
        XCTAssertNil(retrieved3)
    }
    
    func testImageCacheHandlesImageData() async throws {
        let cache = try ImageCache(diskCacheDirectory: testDirectory)
        
        // Simulate image data (JPEG header)
        let imageData = Data([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10])
        
        await cache.set("image.jpg", value: imageData)
        let retrieved = await cache.get("image.jpg")
        
        XCTAssertEqual(retrieved, imageData)
    }
}
