//
//  CacheProtocolTests.swift
//  CacheKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import XCTest
@testable import CacheKit

final class CacheProtocolTests: XCTestCase {
    
    // Mock cache implementation for testing the protocol
    actor MockCache: Cache {
        typealias Key = String
        typealias Value = Data
        
        private var storage: [String: Data] = [:]
        
        func get(_ key: String) async -> Data? {
            return storage[key]
        }
        
        func set(_ key: String, value: Data) async {
            storage[key] = value
        }
        
        func remove(_ key: String) async {
            storage.removeValue(forKey: key)
        }
        
        func removeAll() async {
            storage.removeAll()
        }
        
        func contains(_ key: String) async -> Bool {
            return storage.keys.contains(key)
        }
    }
    
    // MARK: - Tests
    
    func testCacheCanStoreAndRetrieve() async {
        let cache = MockCache()
        let testData = "Hello World".data(using: .utf8)!
        
        await cache.set("test_key", value: testData)
        let retrieved = await cache.get("test_key")
        
        XCTAssertEqual(retrieved, testData)
    }
    
    func testCacheReturnsNilForMissingKey() async {
        let cache = MockCache()
        let retrieved = await cache.get("non_existent_key")
        
        XCTAssertNil(retrieved)
    }
    
    func testCacheCanRemoveValue() async {
        let cache = MockCache()
        let testData = "Hello".data(using: .utf8)!
        
        await cache.set("key", value: testData)
        let beforeRemove = await cache.get("key")
        XCTAssertNotNil(beforeRemove)
        
        await cache.remove("key")
        let afterRemove = await cache.get("key")
        XCTAssertNil(afterRemove)
    }
    
    func testCacheCanRemoveAll() async {
        let cache = MockCache()
        
        await cache.set("key1", value: Data())
        await cache.set("key2", value: Data())
        await cache.set("key3", value: Data())
        
        await cache.removeAll()
        
        let result1 = await cache.get("key1")
        let result2 = await cache.get("key2")
        let result3 = await cache.get("key3")
        
        XCTAssertNil(result1)
        XCTAssertNil(result2)
        XCTAssertNil(result3)
    }
    
    func testCacheContainsKey() async {
        let cache = MockCache()
        let testData = Data()
        
        await cache.set("existing_key", value: testData)
        
        let exists = await cache.contains("existing_key")
        let notExists = await cache.contains("missing_key")
        
        XCTAssertTrue(exists)
        XCTAssertFalse(notExists)
    }
    
    func testCacheCanOverwriteValue() async {
        let cache = MockCache()
        let data1 = "First".data(using: .utf8)!
        let data2 = "Second".data(using: .utf8)!
        
        await cache.set("key", value: data1)
        await cache.set("key", value: data2)
        
        let retrieved = await cache.get("key")
        XCTAssertEqual(retrieved, data2)
    }
}

