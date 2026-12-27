//
//  File.swift
//  CacheKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// Two-tier cache for images (Memory + Disk)
public actor ImageCache: Cache {
    public typealias Key = String
    public typealias Value = Data
    
    private let memoryCache: MemoryCache
    private let diskCache: DiskCache
    
    public init(
        diskCacheDirectory: URL,
        memoryCacheCountLimit: Int = 100,
        memoryCacheTotalCostLimit: Int = 50 * 1024 * 1024
    ) throws {
        self.memoryCache = MemoryCache(
            countLimit: memoryCacheCountLimit,
            totalCostLimit: memoryCacheTotalCostLimit
        )
        self.diskCache = try DiskCache(directory: diskCacheDirectory)
    }
    
    public func get(_ key: String) async -> Data? {
        // Try memory first (fast)
        if let data = await memoryCache.get(key) {
            return data
        }
        
        // Fall back to disk
        if let data = await diskCache.get(key) {
            // Repopulate memory cache
            await memoryCache.set(key, value: data)
            return data
        }
        
        return nil
    }
    
    public func set(_ key: String, value: Data) async {
        // Store in both layers
        await memoryCache.set(key, value: value)
        await diskCache.set(key, value: value)
    }
    
    public func remove(_ key: String) async {
        // Remove from both layers
        await memoryCache.remove(key)
        await diskCache.remove(key)
    }
    
    public func removeAll() async {
        // Clear both layers
        await memoryCache.removeAll()
        await diskCache.removeAll()
    }
    
    public func contains(_ key: String) async -> Bool {
        // Check both layers
        if await memoryCache.contains(key) {
            return true
        }
        return await diskCache.contains(key)
    }
    
    // MARK: - Additional Methods
    
    /// Clears only the memory cache, keeping disk cache intact
    public func clearMemory() async {
        await memoryCache.removeAll()
    }
    
    /// Removes from disk only (for testing purposes)
    func removeFromDiskOnly(_ key: String) async {
        await diskCache.remove(key)
    }
}
