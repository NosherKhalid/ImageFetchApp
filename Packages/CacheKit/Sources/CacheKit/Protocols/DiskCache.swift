//
//  File.swift
//  CacheKit
//
//  Created by Nosher Khalid on 1/18/26.
//

import Foundation
import CoreKit

/// Disk-based cache using FileManager
public actor DiskCache: Cache {
    public typealias Key = String
    public typealias Value = Data
    
    private let directory: URL
    private let fileManager: FileManager
    
    public init(directory: URL, fileManager: FileManager = .default) throws {
        self.directory = directory
        self.fileManager = fileManager
        
        // Create directory if it doesn't exist
        try fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true,
            attributes: nil
        )
    }
    
    public func get(_ key: String) async -> Data? {
        let fileURL = url(for: key)
        return try? Data(contentsOf: fileURL)
    }
    
    public func set(_ key: String, value: Data) async {
        let fileURL = url(for: key)
        try? value.write(to: fileURL, options: .atomic)
    }
    
    public func remove(_ key: String) async {
        let fileURL = url(for: key)
        try? fileManager.removeItem(at: fileURL)
    }
    
    public func removeAll() async {
        guard let contents = try? fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        ) else {
            return
        }
        
        for fileURL in contents {
            try? fileManager.removeItem(at: fileURL)
        }
    }
    
    public func contains(_ key: String) async -> Bool {
        let fileURL = url(for: key)
        return fileManager.fileExists(atPath: fileURL.path)
    }
    
    // MARK: - Private Helpers
    
    private func url(for key: String) -> URL {
        let filename = sanitizeFilename(key)
        return directory.appendingPathComponent(filename)
    }
    
    private func sanitizeFilename(_ key: String) -> String {
        // Convert key to valid filename by hashing
        let hash = key.data(using: .utf8)?.base64EncodedString() ?? key
        return hash.replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
