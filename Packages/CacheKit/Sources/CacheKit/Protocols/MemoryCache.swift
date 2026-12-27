//
//  File.swift
//  CacheKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// In-memory cache using NSCache
public actor MemoryCache: Cache {
    public typealias Key = String
    public typealias Value = Data
    
    private let cache: NSCache<NSString, NSData>
    
    public init(countLimit: Int = 100, totalCostLimit: Int = 50 * 1024 * 1024) {
        self.cache = NSCache<NSString, NSData>()
        self.cache.countLimit = countLimit
        self.cache.totalCostLimit = totalCostLimit // 50MB default
    }
    
    public func get(_ key: String) async -> Data? {
        return cache.object(forKey: key as NSString) as? Data
    }
    
    public func set(_ key: String, value: Data) async {
        let cost = value.count
        cache.setObject(value as NSData, forKey: key as NSString, cost: cost)
    }
    
    public func remove(_ key: String) async {
        cache.removeObject(forKey: key as NSString)
    }
    
    public func removeAll() async {
        cache.removeAllObjects()
    }
    
    public func contains(_ key: String) async -> Bool {
        return cache.object(forKey: key as NSString) != nil
    }
}
