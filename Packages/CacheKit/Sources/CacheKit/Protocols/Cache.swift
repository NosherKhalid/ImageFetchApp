//
//  File.swift
//  CacheKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation

/// Generic cache protocol
public protocol Cache: Actor {
    associatedtype Key
    associatedtype Value
    
    /// Retrieves a value for the given key
    /// - Parameter key: The key to look up
    /// - Returns: The cached value, or nil if not found
    func get(_ key: Key) async -> Value?
    
    /// Stores a value for the given key
    /// - Parameters:
    ///   - key: The key to store the value under
    ///   - value: The value to cache
    func set(_ key: Key, value: Value) async
    
    /// Removes the value for the given key
    /// - Parameter key: The key to remove
    func remove(_ key: Key) async
    
    /// Removes all cached values
    func removeAll() async
    
    /// Checks if a key exists in the cache
    /// - Parameter key: The key to check
    /// - Returns: true if the key exists, false otherwise
    func contains(_ key: Key) async -> Bool
}


