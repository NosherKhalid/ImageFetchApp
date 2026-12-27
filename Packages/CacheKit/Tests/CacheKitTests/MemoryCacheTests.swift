//
//  MemoryCacheTests.swift
//  CacheKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
@testable import CacheKit

final class MemoryCacheTests: XCTestCase {
    
    func testMemoryCacheStoresAndRetrievesData() async {
        let cache = MemoryCache()
        let testData = "Test Data".data(using: .utf8)!
        
        await cache.set("test_key", value: testData)
        let retrieved = await cache.get("test_key")
        
        XCTAssertEqual(retrieved, testData)
    }
    
    func testMemoryCacheReturnsNilForMissingKey() async {
        let cache = MemoryCache()
        let retrieved = await cache.get("non_existent")
        
        XCTAssertNil(retrieved)
    }
    
    func testMemoryCacheCanRemoveValue() async {
        let cache = MemoryCache()
        let testData = Data([1, 2, 3])
        
        await cache.set("key", value: testData)
        let valueBeforeRemove = await cache.get("key")
        XCTAssertNotNil(valueBeforeRemove)
        
        await cache.remove("key")
        let valueAfterRemove = await cache.get("key")
        XCTAssertNil(valueAfterRemove)
    }
    
    func testMemoryCacheCanRemoveAll() async {
        let cache = MemoryCache()
        
        await cache.set("key1", value: Data([1]))
        await cache.set("key2", value: Data([2]))
        await cache.set("key3", value: Data([3]))
        
        await cache.removeAll()
        
        let value1 = await cache.get("key1")
        let value2 = await cache.get("key2")
        let value3 = await cache.get("key3")
        
        XCTAssertNil(value1)
        XCTAssertNil(value2)
        XCTAssertNil(value3)
    }
    
    func testMemoryCacheContainsKey() async {
        let cache = MemoryCache()
        
        await cache.set("existing", value: Data())
        
        let exists = await cache.contains("existing")
        let notExists = await cache.contains("missing")
        
        XCTAssertTrue(exists)
        XCTAssertFalse(notExists)
    }
    
    func testMemoryCacheRespectsCountLimit() async {
        let cache = MemoryCache(countLimit: 2)
        
        await cache.set("key1", value: Data([1]))
        await cache.set("key2", value: Data([2]))
        await cache.set("key3", value: Data([3]))
        
        // NSCache may evict key1 due to count limit
        // We can't guarantee which keys remain, but total should be ≤ 2
        let key1Exists = await cache.contains("key1")
        let key2Exists = await cache.contains("key2")
        let key3Exists = await cache.contains("key3")
        
        let totalCount = [key1Exists, key2Exists, key3Exists].filter { $0 }.count
        XCTAssertLessThanOrEqual(totalCount, 2, "Cache should respect count limit")
    }
    
    func testMemoryCacheHandlesLargeData() async {
        let cache = MemoryCache()
        let largeData = Data(repeating: 0xFF, count: 1024 * 1024) // 1MB
        
        await cache.set("large_key", value: largeData)
        let retrieved = await cache.get("large_key")
        
        XCTAssertEqual(retrieved, largeData)
    }
    
    func testMemoryCacheOverwritesExistingValue() async {
        let cache = MemoryCache()
        let data1 = Data([1, 2, 3])
        let data2 = Data([4, 5, 6])
        
        await cache.set("key", value: data1)
        await cache.set("key", value: data2)
        
        let retrieved = await cache.get("key")
        XCTAssertEqual(retrieved, data2)
    }
}
