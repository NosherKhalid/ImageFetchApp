//
//  DiskCacheTests.swift
//  CacheKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
@testable import CacheKit

final class DiskCacheTests: XCTestCase {
    
    var testDirectory: URL!
    
    override func setUp() async throws {
        // Create a temporary test directory
        testDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: testDirectory, withIntermediateDirectories: true)
    }
    
    override func tearDown() async throws {
        // Clean up test directory
        try? FileManager.default.removeItem(at: testDirectory)
    }
    
    func testDiskCacheStoresAndRetrievesData() async throws {
        let cache = try DiskCache(directory: testDirectory)
        let testData = "Test Data".data(using: .utf8)!
        
        await cache.set("test_key", value: testData)
        let retrieved = await cache.get("test_key")
        
        XCTAssertEqual(retrieved, testData)
    }
    
    func testDiskCacheReturnsNilForMissingKey() async throws {
        let cache = try DiskCache(directory: testDirectory)
        let retrieved = await cache.get("non_existent")
        
        XCTAssertNil(retrieved)
    }
    
    func testDiskCacheCanRemoveValue() async throws {
        let cache = try DiskCache(directory: testDirectory)
        let testData = Data([1, 2, 3])
        
        await cache.set("key", value: testData)
        let beforeRemove = await cache.get("key")
        XCTAssertNotNil(beforeRemove)
        
        await cache.remove("key")
        let afterRemove = await cache.get("key")
        XCTAssertNil(afterRemove)
    }
    
    func testDiskCacheCanRemoveAll() async throws {
        let cache = try DiskCache(directory: testDirectory)
        
        await cache.set("key1", value: Data([1]))
        await cache.set("key2", value: Data([2]))
        await cache.set("key3", value: Data([3]))
        
        await cache.removeAll()
        
        let result1 = await cache.get("key1")
        let result2 = await cache.get("key2")
        let result3 = await cache.get("key3")
        
        XCTAssertNil(result1)
        XCTAssertNil(result2)
        XCTAssertNil(result3)
    }
    
    func testDiskCacheContainsKey() async throws {
        let cache = try DiskCache(directory: testDirectory)
        
        await cache.set("existing", value: Data())
        
        let exists = await cache.contains("existing")
        let notExists = await cache.contains("missing")
        
        XCTAssertTrue(exists)
        XCTAssertFalse(notExists)
    }
    
    func testDiskCachePersistsAcrossInstances() async throws {
        let testData = "Persistent Data".data(using: .utf8)!
        
        // First cache instance
        do {
            let cache1 = try DiskCache(directory: testDirectory)
            await cache1.set("persist_key", value: testData)
        }
        
        // Second cache instance (same directory)
        let cache2 = try DiskCache(directory: testDirectory)
        let retrieved = await cache2.get("persist_key")
        
        XCTAssertEqual(retrieved, testData)
    }
    
    func testDiskCacheHandlesLargeData() async throws {
        let cache = try DiskCache(directory: testDirectory)
        let largeData = Data(repeating: 0xFF, count: 5 * 1024 * 1024) // 5MB
        
        await cache.set("large_key", value: largeData)
        let retrieved = await cache.get("large_key")
        
        XCTAssertEqual(retrieved, largeData)
    }
    
    func testDiskCacheOverwritesExistingValue() async throws {
        let cache = try DiskCache(directory: testDirectory)
        let data1 = Data([1, 2, 3])
        let data2 = Data([4, 5, 6])
        
        await cache.set("key", value: data1)
        await cache.set("key", value: data2)
        
        let retrieved = await cache.get("key")
        XCTAssertEqual(retrieved, data2)
    }
    
    func testDiskCacheCreatesDirectoryIfNeeded() async throws {
        let newDirectory = testDirectory.appendingPathComponent("new_cache")
        
        // Directory doesn't exist yet
        XCTAssertFalse(FileManager.default.fileExists(atPath: newDirectory.path))
        
        // DiskCache should create it
        let cache = try DiskCache(directory: newDirectory)
        await cache.set("key", value: Data())
        
        // Directory should now exist
        XCTAssertTrue(FileManager.default.fileExists(atPath: newDirectory.path))
    }
}

